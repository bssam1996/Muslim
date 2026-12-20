# Web prayer notifications for Muslim

## Recommended setup

Use **standard Web Push** for prayer alerts and reminders. Keep the Flutter web app on `https://muslim.bplusplus.uk` and FastAPI on `https://api-muslim.bplusplus.uk`. Add one background worker to the mini PC's existing Docker Compose stack and use the **deployed PostgreSQL instance** to store subscriptions and scheduled alerts. The worker can reuse MuslimAPI's prayer-time calculations and keep scheduling after the visitor closes Muslim. [Current deployment](README.md#container-deployment) · [Web Push API](https://developer.mozilla.org/en-US/docs/Web/API/Push_API)

```mermaid
flowchart LR
    Web[Flutter web app] -->|Opt in and sync settings| API[MuslimAPI]
    API --> DB[(Existing PostgreSQL)]
    DB --> Worker[Prayer notification worker]
    Worker --> Push[Browser push service]
    Push --> Browser[Notification on phone or desktop]
```

Reuse the existing Cloudflare Tunnel routes, Nginx on host port `8004`, the API on host port `8003` and the GHCR deployment. Both projects publish `linux/amd64` and `linux/arm64` images. The worker uses the same MuslimAPI image, so Docker can select the correct platform on either architecture. The live mini PC's exact architecture is unverified. [Compose configuration](compose.yaml) · [Web image workflow](.github/workflows/publish-web-image.yml) · [MuslimAPI deployment notes](../MuslimAPI/DOCKER.md)

## What users get

- Open **Prayer notifications**, confirm the saved prayer location, then tap **Enable on this browser**. The screen shows the next planned alert and offers a real **Send test notification** button. Subscriptions belong to a browser profile. An installed web app that uses the same profile shares its subscription.
- Offer the master switch, the same prayer time choices as Android, and one optional advance reminder per prayer. Use English and Arabic message presets in the first release. A tap opens Muslim's prayer timetable.
- Supported browsers can receive alerts with the Muslim tab closed. On iPhone and iPad, users need iOS or iPadOS 16.4 or later and must add Muslim to the Home Screen before opting in from the installed app. Delivery depends on the browser, device and internet connection. [MDN Push API](https://developer.mozilla.org/en-US/docs/Web/API/Push_API) · [WebKit setup for iPhone and iPad](https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/)
- Web alerts use the browser and operating system's notification behavior. Keep automatic Adhan playback, exact alarms, forced sound and volume controls on Android. A user can tap through to play Adhan in Muslim. [Browser media playback rules](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Autoplay)

## What to add or change

| Area | Change |
| --- | --- |
| Flutter | Expose **Prayer notifications** on the web in `lib/home_page.dart` and route it through `lib/shared/app_navigation.dart`. Add a web view beside the existing Android screen in `lib/UI/prayer_notifications/`. Reuse prayer and reminder choices and add English and Arabic text for browser permission, install and sync states. Keep the Android scheduler and audio code on their native path. |
| Browser | Register `web/prayer-push-sw.js` with the dedicated `prayer-push/` scope through a web adapter using the existing `package:web`. Flutter's offline service worker uses the root scope. Reuse the manifest and icons. Check browser support and fetch the public VAPID key before enabling the button. Request permission on tap, subscribe, show the alert from the service worker, and focus or open Muslim on tap. Reconnect existing subscriptions to the dedicated worker and remove their legacy root subscriptions after the server accepts the new registration. Serve the worker as JavaScript with cache revalidation through Nginx and Cloudflare. [Flutter web initialization](https://docs.flutter.dev/platform-integration/web/initialization) · [MDN subscription API](https://developer.mozilla.org/en-US/docs/Web/API/PushManager/subscribe) |
| MuslimAPI | Add `/v1/web-push/` endpoints for the public key, subscription creation and renewal, settings, status, test and removal. Use a per-browser token to manage each subscription without an account. Allow the Muslim web origin on these routes with a narrower CORS policy than the API's current public routes. [Current API setup](../MuslimAPI/main.py) · [MDN CORS guide](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS) |
| PostgreSQL | Use a dedicated `muslim` database and a limited runtime role on the existing server. Add Psycopg and a migration for subscription and scheduled alert tables, with an index on pending alert due times. Give only the API and worker a database connection through the private network and store the connection string as a deployment secret. [Psycopg installation](https://www.psycopg.org/psycopg3/docs/basic/install.html) |
| Worker | Run one worker from the same MuslimAPI image with a separate command. It calculates alerts, claims due jobs in PostgreSQL and sends them with `pywebpush`. Give it a health check. Keep it off public ingress and mount the private VAPID key only there. [Python Web Push library](https://pypi.org/project/pywebpush/) |
| Privacy and abuse controls | Store the subscription, saved location, calculation settings, language and enabled alerts. Update `Privacy Policy.md` to explain this and remove the record when the user unsubscribes. Rate-limit registration and test sends. Use fixed test text and approved HTTPS push-provider hosts. Block private network destinations and redirects. Keep coordinates, endpoint URLs and tokens out of logs. [OWASP guidance for server-side URLs](https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html) |

## How prayer timing stays correct

1. Sync the saved location, calculation method, Asr school, minute adjustments, language and alert settings when they change. Use the same settings as the web timetable. Use the timezone resolved for the saved location and tell users that the schedule follows that location until they change it.
2. Have the backend keep the next seven days of alerts ready and extend that window daily. Reuse the Python engine's timezone-aware prayer instants before they are formatted for display. Store due times in UTC so daylight saving, a reminder before midnight and a tuned prayer time across midnight retain the right date. Refresh future jobs when a setting changes. [Existing prayer-time engine](../MuslimAPI/utils/prayer_times/engine.py)
3. Claim each job in a short PostgreSQL transaction and give the claim an expiry so a restart can recover it. Use a unique alert ID in the database and as the browser notification tag. Retry briefly, expire late alerts and remove expired subscriptions. A reminder expires by its prayer time. Turning alerts off cancels pending jobs. A push the browser service already accepted can still arrive. [PostgreSQL row locking](https://www.postgresql.org/docs/current/sql-select.html#SQL-FOR-UPDATE-SHARE) · [Web Push delivery and expiry](https://www.rfc-editor.org/rfc/rfc8030.html#section-5.2)

## What the worker looks like

The worker is a small Python process in `MuslimAPI/utils/web_push/worker.py`. It runs alongside FastAPI in its own container using the same image. FastAPI saves settings and queues test notifications. The worker extends the prayer schedule and sends due alerts. If Fajr is at 05:40 and someone picks a ten-minute reminder, the worker has two PostgreSQL jobs to process around 05:30 and 05:40.

The worker loop in pseudocode:

```python
while running:
    refresh_schedules_if_due()
    alert = claim_next_due_alert()
    if alert is None:
        record_heartbeat()
        sleep(15)
        continue

    if alert_is_still_enabled_and_current(alert):
        send_and_record_result(alert)
    else:
        cancel_or_expire(alert)
    record_heartbeat()
```

The claim is saved before making the HTTPS request so the database transaction stays short. The worker checks that the alert is still timely and matches the latest settings. It records whether the push service accepted the alert, retries temporary failures before expiry, and removes subscriptions the provider reports as expired. If the database drops out, the worker backs off and resumes with the same queue when it reconnects. [PostgreSQL row locking](https://www.postgresql.org/docs/current/sql-select.html#SQL-FOR-UPDATE-SHARE) · [Web Push subscription expiry](https://www.rfc-editor.org/rfc/rfc8030.html#section-7.3)

The [Compose overlay](compose.web-push.yaml) runs the [worker](../MuslimAPI/utils/web_push/worker.py) with the same image tag as the API. Both services get the database secret. Only the worker receives the private VAPID key. Its health check reads the last successful loop heartbeat, independent of the API's HTTP health check.

## Mini PC rollout

Use [`.env.docker.example`](.env.docker.example) as the list of Compose variables. On the mini PC, copy it to `.env` if the deployment directory has no `.env`, or merge the settings into the existing file. Only the image tags, network bindings, public origin, VAPID public key, contact URL and secret file paths belong in these variables.

1. Create the dedicated `muslim` database and a login limited to that database on the deployed PostgreSQL instance. Make PostgreSQL reachable privately from both containers. If it runs in another Docker Compose project, join `api` and `prayer-push-worker` to its existing private network as well as their default network and use the PostgreSQL service name. If it runs directly on a host, use its private address and allow connections from the containers. Keep the worker's outbound HTTPS access for browser push delivery.
2. From the deployment directory, put the database connection URI in the file named by `WEB_PUSH_DATABASE_URL_SECRET` (default `secrets/muslim_database_url`). It should have the form `postgresql://USER:PASSWORD@PRIVATE_HOST:5432/muslim`. Generate the VAPID key once at `WEB_PUSH_VAPID_KEY_SECRET` (default `secrets/muslim_vapid_key`) using `openssl ecparam -name prime256v1 -genkey -noout -out secrets/muslim_vapid_key`. Keep both files private and readable by the API image's container user (UID `10001`). Reuse the same VAPID key across updates so existing subscriptions keep working. Include the database and key in your backups. [Docker Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/)
3. Once GHCR has published both images, set `MUSLIM_API_IMAGE=ghcr.io/bssam1996/muslimapi:latest` and `MUSLIM_WEB_IMAGE=ghcr.io/bssam1996/muslim-web:latest` in the deployment `.env`, or use the published `sha-...` tags. Pull the images and print the public key. Put the output in `.env` as `WEB_PUSH_PUBLIC_KEY`. The private key stays in the secret file. `WEB_PUSH_ORIGIN` defaults to `https://muslim.bplusplus.uk`.

   ```sh
   docker compose -f compose.yaml -f compose.web-push.yaml pull
   docker compose -f compose.yaml -f compose.web-push.yaml run --rm --no-deps prayer-push-worker python -m utils.web_push.worker public-key
   ```

4. Apply the migration using a login with permission to create the tables in the `muslim` database, then start the stack. The migration command uses the configured database secret and can be rerun. If migrations use a separate login, run it with that connection and grant the runtime login access to the new tables.

   ```sh
   docker compose -f compose.yaml -f compose.web-push.yaml run --rm --no-deps prayer-push-worker python -m utils.web_push.worker migrate
   docker compose -f compose.yaml -f compose.web-push.yaml up -d
   docker compose -f compose.yaml -f compose.web-push.yaml ps
   docker compose -f compose.yaml -f compose.web-push.yaml logs --tail=100 prayer-push-worker
   ```

5. On production, open **Prayer notifications**, enable the browser, tap **Send test notification**, then close the tab promptly. Confirm the notification arrives and opens Muslim. Check that the next scheduled alert matches the timetable for the saved location. On iPhone, start from the installed Home Screen app. Worker health and provider failures appear in Compose status and logs.

To roll back, stop `prayer-push-worker` with the overlay, set `MUSLIM_WEB_IMAGE` and `MUSLIM_API_IMAGE` to the previous GHCR tags in the deployment `.env`, then pull and start the two services using `compose.yaml`. Keep the PostgreSQL tables and VAPID key for a later re-enable. Pushes already accepted by a browser provider may still appear briefly.
