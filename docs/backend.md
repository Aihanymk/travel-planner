# Backend setup (MockAPI.io)

1. Sign in at mockapi.io → **New project** → name it `travel-planner`. Copy the project URL: `https://<project-id>.mockapi.io/api/v1`.
2. **New resource** → name `trips`. Schema (types as MockAPI offers them):

| Field | Type |
|---|---|
| id | Object ID (default) |
| countryCode | String |
| countryName | String |
| startDate | String (ISO date, e.g. 2027-04-01T00:00:00.000) |
| endDate | String |
| budget | Number |
| notes | String |
| rating | Number |
| status | String (planned / booked / done) |

3. Put `<project-id>.mockapi.io` into `TRIPS_HOST` in `env/local.json` and `env/prod.json`.
4. In Postman: `GET`, `POST` (expect **201**), `PUT /trips/1` (200), `DELETE /trips/1` (200). Screenshot → `docs/postman-trips.png`.

# REST Countries (catalogue)

1. Sign up at restcountries.com → **API Keys** → create a free key.
2. Copy `env/keys.example.json` to `env/keys.local.json` (gitignored) and put the key in `COUNTRIES_KEY`.
3. In Postman: `GET https://api.restcountries.com/countries/v5?q=kaz&api-key=<key>`. Screenshot → `docs/postman-countries.png`.
