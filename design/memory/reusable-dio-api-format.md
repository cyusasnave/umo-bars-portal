---
name: reusable-dio-api-format
description: "The user's reusable Dio + Riverpod API format is the standard for new Flutter apps, replacing the bars app's http + provider layer"
metadata:
  node_type: memory
  type: reference
  originSessionId: 1c805d48-15bc-40cb-a275-7aad0d070db7
  modified: 2026-11-28T11:32:24.527Z
---

Repo: https://github.com/cyusasnave/reusabe_api_with_dio (private), cloned on 2026-11-28 to `~/Desktop/Workspace/Learnings/flutter_projects/reusabe_api_with_dio`. Its `.env` is committed; never copy it into another app.

Format: Dio 5, Riverpod 3 with codegen (`@riverpod`), fpdart `Either`, flutter_secure_storage, flutter_dotenv.
- `lib/common/api/`: `ApiClient<E>.execute()` → `Either<E, Response<T>>`, `download()`; `ApiConfig`/`Environment` from `.env`; `NetworkRequest` → `ApiRequest<T>` (decoder), `MultipartRequest`, `FileDownloadRequest`; `AccessTokenStore`/`AccessTokenProvider` + `AuthorizationInterceptor` (per-request `requiresAuthentication`); `ExceptionMapper<E>`.
- `lib/common/exception/`: sealed `ApiException` + `ApiExceptionMapper` (reads `message`, 422 `errors`).
- Per feature: model → one request class per endpoint → repository (`execute` then `match`, throw on Left) → repository provider → AsyncNotifier with a `CancelToken` cancelled on dispose; ProviderScope `retry` policy for network/timeout only.

**Why:** on 2026-11-28 the user asked to use this format instead of the one in umo-pos-bars-app (`services/api_service.dart`, http + provider).

**How to apply:** for [[umo-bars-portal-decisions]] and other new Flutter apps, build the API layer this way. Extensions the demo lacks for the Umo API: refresh-token QueuedInterceptor (`/auth/user/refresh-token?rotateRefreshToken=true`), `Accept-Language` + `X-Business-Id` headers, `{data, message}` and paged `{data, pagination, metadata}` envelopes, 409 ConflictException.
