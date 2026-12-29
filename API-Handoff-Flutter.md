# Flutter API Handoff

## Connection

- Base URL: `http://<API_HOST>:5274`
- API prefix: `/api/v1`
- Local desktop: `http://localhost:5274`
- Android emulator: use `http://10.0.2.2:5274` if the API is bound to the host loopback.
- Swagger: `<BASE_URL>/swagger`
- Health: `<BASE_URL>/health`

In Development, the API reads `Instapay:DestinationLink` and the local PostgreSQL connection from `appsettings.Development.json`. Start the local database with `docker compose up -d db`, then run `dotnet run --project src/Egypto.Api/Egypto.Api.csproj`. Development email is mocked; OTPs are written to the API log. OTP and refresh-token state is persisted in PostgreSQL and survives API restarts.

For Flutter Web, set `Cors:AllowedOrigins` in the API configuration to include the web app's exact origin. Native Flutter clients do not use browser CORS.

## Headers and authorization

- JSON requests: `Content-Type: application/json`
- Upload requests: `Content-Type: multipart/form-data` (let the HTTP client generate the boundary)
- Public endpoints need no authorization.
- Authenticated endpoints: `Authorization: Bearer <accessToken>`
- Admin endpoints additionally require an account provisioned with the Admin role/claim. Public registration only accepts `Guest` or `Host`.

Responses use camelCase JSON. Application errors use `application/problem+json` with `title`, `status`, `detail`, `traceId`, and, for validation failures, an `errors` object. Framework authentication challenges/forbids may return an empty `401` or `403`.

## Authentication

All paths below are relative to `/api/v1`.

| Method and path | Request | Success response |
|---|---|---|
| `POST /auth/register` | `{ "firstName": "A", "lastName": "B", "email": "a@example.com", "password": "Password1!", "role": "Guest" }` (`role`: `Guest` or `Host`) | `201` `{ userId, email, message }`. Sends a six-digit email OTP. Password: 8–128 characters, uppercase, lowercase, digit, and special character. |
| `POST /auth/verify-otp` | `{ "email": "a@example.com", "otp": "123456" }` | `200` `{ message }` |
| `POST /auth/resend-otp` | `{ "email": "a@example.com" }` | `200` `{ message }` |
| `POST /auth/login` | `{ "email": "a@example.com", "password": "Password1!" }` | `200` `{ accessToken, refreshToken, expiresIn, user }` |
| `POST /auth/refresh` | `{ "refreshToken": "<refreshToken>" }` | `200` `{ accessToken, refreshToken }`. Refresh tokens rotate; use the returned token next time. |
| `POST /auth/logout` | `{}` (authenticated) | `200` `{ message }`. Revokes all refresh tokens for the current user. |
| `POST /auth/forgot-password` | `{ "email": "a@example.com" }` | `200` `{ message }` |
| `POST /auth/reset-password` | `{ "email": "a@example.com", "code": "123456", "newPassword": "NewPassword1!" }` | `200` `{ message }` |

`user` in the login response contains `{ id, firstName, lastName, email, phone, isHost, isAdmin, identityVerificationStatus }`.

## Profile

Authenticated routes:

| Method and path | Request | Success response |
|---|---|---|
| `GET /profile` | — | `200` `{ id, firstName, lastName, email, phone, isHost, isAdmin, identityVerificationStatus, createdAt }` |
| `PUT /profile` | `{ "firstName": "A", "lastName": "B", "phone": "+201..." }` (`phone` may be `null`) | `200` profile response |
| `PUT /profile/password` | `{ "currentPassword": "...", "newPassword": "..." }` | `200` `{ message }` |
| `PUT /profile/instapay-identifier` | `{ "identifier": "..." }` (`identifier` may be `null`) | `200` profile response, including `instapayIdentifier` |
| `POST /profile/activate-host` | — | `200` profile response |

## Identity verification

Authenticated routes:

| Method and path | Request | Success response |
|---|---|---|
| `POST /identity` | Multipart fields `Selfie`, `NationalIdFront`, and `NationalIdBack`; JPEG, PNG, or WebP, max 5 MB each | `200` `{ status, submittedAt, message }` |
| `GET /identity/status` | — | `200` `{ status, submittedAt, reviewedAt }` |

Admin routes (Bearer token for an Admin account):

| Method and path | Request | Success response |
|---|---|---|
| `GET /admin/identity/pending?pageNumber=1&pageSize=20` | — | `200` paginated `{ items: [{ userId, firstName, lastName, email, status, submittedAt }], pageNumber, pageSize, totalPages, totalCount, hasPreviousPage, hasNextPage }` |
| `GET /admin/identity/{userId}` | — | `200` `{ userId, firstName, lastName, email, status, submittedAt, documents: { selfieViewUrl, nationalIdFrontViewUrl, nationalIdBackViewUrl } }` |
| `POST /admin/identity/{userId}/approve` | — | `200` `{ userId, status, reviewedAt, message }` |
| `POST /admin/identity/{userId}/reject` | — | `200` `{ userId, status, reviewedAt, message }` |

## Host properties and media

Property creation, editing, host listing, submission, and image management require a Host token.

`Location` below has `country`, `governorate`, `city`, `district`, `street`, `buildingNumber`, `address`, `latitude`, and `longitude`. Nullable address fields may be `null`.

Every image field in these responses - `coverImageUrl` on the property list, the search list and the booking responses, and `url` on each entry of `images` - is a relative path such as `/api/v1/media/properties/{propertyId}/{file}.png`. Resolve it against the API base URL you already use for these calls, for example `Uri.parse(apiBase).resolve(coverImageUrl)`, and hand the result to your image loader. It is not a storage key: do not prepend `/media` yourself. A property with no cover image returns `null`.

`images` comes back ordered by `displayOrder` ascending, with the image id as the tie-break, so render the list in the order it arrives and do not re-sort it.

`PUT /properties/{propertyId}/images/{imageId}/cover` makes that image the cover and moves it to `displayOrder` 0, shifting the images that were ahead of it down one, so the cover is always the first image in the list. An image id that does not belong to the property is a `404`, on set-cover and on reorder alike.

`PUT /properties/{propertyId}/images/{imageId}/cover` makes that image the cover and moves it to `displayOrder` 0, shifting the images that were ahead of it down one, so the cover is always the first image in the list. An image id that does not belong to the property is a `404`.

| Method and path | Request | Success response |
|---|---|---|
| `POST /properties` | `{ title, description, beds, rooms, guests, bathrooms, nightlyPrice, location, amenityIds: [] }` | `201` `{ id, status, createdAt }` |
| `PUT /properties/{id}` | Same fields as create | `200` `{ id, status, updatedAt }` |
| `GET /properties/host?pageNumber=1&pageSize=20` | — | `200` paginated `{ items: [{ id, title, status, nightlyPrice, city, coverImageUrl, createdAt }], pageNumber, pageSize, totalPages, totalCount, hasPreviousPage, hasNextPage }` |
| `POST /properties/{id}/submit` | — | `200` `{ id, status, submittedAt }` |
| `POST /properties/{propertyId}/images` | Multipart, repeat `Files` for each JPEG/PNG/WebP image; max 5 MB each, max 10 images per property | `201` array of `{ id, url, displayOrder, isCover }`, where `url` is the same relative media path the read endpoints return |
| `PUT /properties/{propertyId}/images/reorder` | `{ "imageOrders": [{ "imageId": "<guid>", "displayOrder": 0 }] }` | `200` boolean |
| `PUT /properties/{propertyId}/images/{imageId}/cover` | — | `200` boolean |
| `DELETE /properties/{propertyId}/images/{imageId}` | — | `200` boolean |

Admin property review requires an Admin token:

| Method and path | Request | Success response |
|---|---|---|
| `GET /admin/properties/pending?pageNumber=1&pageSize=20` | — | `200` paginated `{ items: [{ id, title, city, nightlyPrice, status, submittedAt, hostName }], pageNumber, pageSize, totalPages, totalCount, hasPreviousPage, hasNextPage }` |
| `GET /admin/properties/{id}` | — | `200` `{ id, host, title, description, beds, rooms, guests, bathrooms, nightlyPrice, status, createdAt, updatedAt, reviewedAt, reviewedByAdminId, location, amenities, images }` |
| `POST /admin/properties/{id}/approve` | — | `200` `{ id, status, reviewedAt, message }` |
| `POST /admin/properties/{id}/reject` | — | `200` `{ id, status, reviewedAt, message }` |

## Public discovery

| Method and path | Request | Success response |
|---|---|---|
| `GET /amenities` | — | `200` array of `{ id, name }` |
| `GET /search/properties?city=Cairo&checkIn=2026-12-10&checkOut=2026-12-12&guests=2&pageNumber=1&pageSize=20` | Query values are optional; dates use `YYYY-MM-DD` | `200` paginated `{ items: [{ id, title, nightlyPrice, city, guests, beds, coverImageUrl }], pageNumber, pageSize, totalPages, totalCount, hasPreviousPage, hasNextPage }` |
| `GET /properties/{id}` | — | `200` public property details: `{ id, title, description, host, beds, rooms, guests, bathrooms, nightlyPrice, location, amenities, images }` |
| `GET /properties/{propertyId}/availability?month=12&year=2026` | Month 1–12 and year | `200` `{ propertyId, month, year, unavailableDates }` |
| `GET /media/{storageKey}` | Anonymous. This is the target of the image paths above; the key is the path after `/api/v1/media/`, slashes included | `200` image/file content |

## Guest bookings

| Method and path | Request | Success response |
|---|---|---|
| `GET /bookings` | Query params: `pageNumber` (default `1`), `pageSize` (default `20`, max `50`), `status` (optional case-insensitive booking status name: `awaitingPayment`, `pendingPaymentReview`, `pending`, `confirmed`, `completed`, `rejected`, `expired`), `from`/`to` (optional `YYYY-MM-DD`; inclusive window on the booking check-in date) | `200` paginated `{ items: [{ id, propertyId, propertyTitle, coverImageUrl, checkInDate, checkOutDate, status, financialSnapshot, createdAt }], pageNumber, pageSize, totalPages, totalCount, hasPreviousPage, hasNextPage, counts }` |

- `counts` is `{ all, awaitingPayment, pendingPaymentReview, pending, confirmed, completed, rejected, expired }`; all eight keys are always present (`0` when a status has no bookings in the window). Counts respect the `from`/`to` window but ignore the `status` filter, so badges match the paged list.
- An invalid `status` value returns `400 ValidationFailed` with the message `Status is invalid.`; `from` later than `to` returns `400 ValidationFailed`.
- `pageSize` above `50` returns `400` rather than being clamped; keep it at or below `50`.
- The endpoint requires an authenticated guest account; anonymous callers receive `401`.

## Common errors

Status codes below are from the API's Problem Details mapping; validation failures include field-level `errors`.

| HTTP | `title` / code | Meaning |
|---|---|---|
| `400` | `ValidationFailed` | Invalid request fields or body |
| `400` | `InvalidOtp`, `InvalidResetCode`, `OtpResendCooldown` | Invalid/expired code or OTP resend cooldown |
| `400` | `InvalidAmenityId`, `IdentityAlreadyVerified` | Invalid amenity or identity is already verified |
| `400` | `ValidationFailed` | Invalid upload or request fields; inspect the `errors` object for per-field messages |
| `400` | `DomainError` or another domain code | Request violates a domain/business rule |
| `401` | `InvalidCredentials` | Incorrect login credentials |
| `401` | `InvalidRefreshToken` | Refresh token is invalid, expired, or revoked |
| `401` | — | Missing or invalid access token |
| `403` | `EmailNotVerified` | Verify email before login |
| `403` | `IdentityNotVerified` | Identity review is required for the attempted operation |
| `403` | `UnauthorizedAction` | Authenticated account lacks the required access |
| `404` | `ResourceNotFound` | Resource not found or unavailable |
| `409` | `EmailAlreadyRegistered` | Email is already registered |
| `409` | `DatesUnavailable` | Requested dates conflict with an existing booking |
| `409` | `InvalidStateTransition`, `IdentityAlreadyPending`, `MaxImagesReached` | Resource cannot be changed in its current state or limit reached |
| `500` | `InternalServerError` | Unexpected server error; use `traceId` when reporting |

## Not ready for Flutter integration

Booking creation/payment receipt review, collection confirmation, host settlement/payout, refund, and dispute workflows are outside this pre-booking handoff and are not an integration contract yet. Do not rely on booking payment or settlement behavior until that API slice is separately verified and published.

## Smoke-test result

Verified against the local Development API and PostgreSQL on 2026-12-02:

| Flow | Result | HTTP |
|---|---|---|
| API boot, database health, and OpenAPI document | PASS | `200`, `200` |
| Public amenities | PASS | `200` |
| Guest register → API restart → OTP verify → login | PASS | `201`, `200`, `200` |
| Refresh rotation; previous refresh token rejected | PASS | `200`, `401` |
| Logout; refresh token rejected afterward | PASS | `200`, `401` |
