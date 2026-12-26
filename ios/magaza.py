"""App Store Connect hazirligi: anahtari dener, uygulama kimligini kaydeder, takim kimligini bulur.

Ortam: ASC_KEY_ID, ASC_ISSUER_ID, ASC_P8_YOLU, PAKET. Ciktilar GITHUB_OUTPUT dosyasina yazilir.
"""
import json, os, sys, time, urllib.error, urllib.parse, urllib.request

import jwt

PAKET = os.environ["PAKET"]


def istek(yol, govde=None):
    simdi = int(time.time())
    jeton = jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": simdi, "exp": simdi + 600, "aud": "appstoreconnect-v1"},
        open(os.environ["ASC_P8_YOLU"]).read(), algorithm="ES256", headers={"kid": os.environ["ASC_KEY_ID"]})
    r = urllib.request.Request("https://api.appstoreconnect.apple.com/v1/" + yol,
                               data=json.dumps(govde).encode() if govde else None,
                               headers={"Authorization": "Bearer " + jeton, "Content-Type": "application/json"})
    try:
        return json.load(urllib.request.urlopen(r, timeout=60))
    except urllib.error.HTTPError as e:
        ayrinti = e.read().decode(errors="replace")[:1500]
        if e.code == 401:
            dur("Apple anahtari kabul etmedi. p8 dosyasi bu Key ID'ye ait mi, tamami yapistirildi mi?\n" + ayrinti)
        dur("Apple %s yanitini verdi: %s" % (e.code, ayrinti))


def dur(ne):
    print("::error::" + ne.replace("\n", "%0A"))
    sys.exit(1)


def ara(tur, alan):
    # Apple suzgeci on eke gore de eslesebilir; tam esitlik aranir
    liste = istek("%s?filter[%s]=%s&limit=200" % (tur, alan, urllib.parse.quote(PAKET)))["data"]
    return next((k for k in liste if k["attributes"][alan if tur == "apps" else "identifier"] == PAKET), None)


kimlik = ara("bundleIds", "identifier")
if kimlik is None:
    kimlik = istek("bundleIds", {"data": {"type": "bundleIds", "attributes": {
        "identifier": PAKET, "name": "Hurda Ustasi", "platform": "IOS"}}})["data"]
    print("Uygulama kimligi kaydedildi:", PAKET)
takim = kimlik["attributes"].get("seedId") or dur("Takim kimligi okunamadi")

if ara("apps", "bundleId") is None:
    dur("App Store Connect'te bu uygulama henuz yok. Apps > + > New App ile %s kimligini secip olustur, "
        "sonra bu isi yeniden calistir." % PAKET)
with open(os.environ["GITHUB_OUTPUT"], "a") as c:
    c.write("takim=%s\n" % takim)
print("Anahtar, kimlik ve uygulama kaydi hazir.")
