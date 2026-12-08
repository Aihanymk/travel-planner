/// One object from REST Countries v5 `data.objects`, trimmed to the fields
/// the app reads plus a few it ignores.
const kazakhstanJson = '''
{
  "names": { "common": "Kazakhstan", "official": "Republic of Kazakhstan" },
  "codes": { "alpha_2": "KZ", "alpha_3": "KAZ", "ccn3": "398" },
  "capitals": [
    { "name": "Astana", "coordinates": { "lat": 51.16, "lng": 71.45 }, "attributes": {} }
  ],
  "region": "Asia",
  "subregion": "Central Asia",
  "area": { "kilometers": 2724900, "miles": 1052089.6 },
  "population": 20592571,
  "flag": { "emoji": "🇰🇿", "url_png": "https://example.com/kz.png", "description": "Sky blue" },
  "languages": [ { "name": "Kazakh", "iso639_1": "kk" }, { "name": "Russian", "iso639_1": "ru" } ],
  "currencies": [ { "code": "KZT", "name": "Kazakhstani tenge", "symbol": "₸" } ],
  "links": { "google_maps": "https://goo.gl/maps/x", "wikipedia": "https://en.wikipedia.org/wiki/Kazakhstan" },
  "coordinates": { "lat": 48, "lng": 68 }
}
''';

String countriesPage(String objects) =>
    '{"data": {"objects": [$objects], "meta": {"total": 1}}}';
