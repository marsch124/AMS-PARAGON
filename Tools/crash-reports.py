#!/usr/bin/env python3
"""Fetches the newest TestFlight crash reports to this Mac (audit 33).

    Tools/crash-reports.py            # the 3 newest
    Tools/crash-reports.py 10         # the 10 newest (20 at most)

The repository is public, so GitHub only counts the reports; their content is fetched here.
They are saved outside the repository, in ~/Library/Logs/PARAGON crash reports/. It uses the
App Store Connect key that Tools/ship.sh uses (ship.env) and only reads. Needs nothing beyond
what macOS has: /usr/bin/openssl signs the request.
"""
import base64, json, os, subprocess, sys, time, urllib.parse, urllib.request

ENV = os.path.expanduser("~/Documents/01 Leisure/30 App Development/Apple Developer/AMS PARA/ship.env")
OUT = os.path.expanduser("~/Library/Logs/PARAGON crash reports")
BASE = "https://api.appstoreconnect.apple.com"
BUNDLE_ID = "com.schabbauer.AMSPara"


def b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def raw_signature(der):
    """openssl writes SEQUENCE(INTEGER r, INTEGER s); the token wants r and s, 32 bytes each."""
    i = 2 if der[1] < 0x80 else 2 + (der[1] & 0x7F)
    parts = []
    for _ in range(2):
        length = der[i + 1]
        parts.append(int.from_bytes(der[i + 2:i + 2 + length], "big").to_bytes(32, "big"))
        i += 2 + length
    return b"".join(parts)


def token(key_path, key_id, issuer):
    now = int(time.time())
    head = {"alg": "ES256", "kid": key_id, "typ": "JWT"}
    body = {"iss": issuer, "iat": now, "exp": now + 15 * 60, "aud": "appstoreconnect-v1"}
    signed = b64(json.dumps(head).encode()) + "." + b64(json.dumps(body).encode())
    der = subprocess.run(["/usr/bin/openssl", "dgst", "-sha256", "-sign", key_path],
                         input=signed.encode(), capture_output=True, check=True).stdout
    return signed + "." + b64(raw_signature(der))


def main():
    how_many = max(1, min(20, int(sys.argv[1]) if len(sys.argv) > 1 else 3))
    values = subprocess.run(
        ["/bin/bash", "-c", 'source "$1" && printf "%s\\n" "$KEY_PATH" "$KEY_ID" "$ISSUER_ID"', "-", ENV],
        capture_output=True, text=True)
    lines = values.stdout.splitlines()
    if values.returncode or len(lines) != 3 or not all(lines):
        sys.exit("Could not read KEY_PATH, KEY_ID and ISSUER_ID from ship.env.")
    auth = {"Authorization": "Bearer " + token(*lines)}

    def get(path, **params):
        url = BASE + path + ("?" + urllib.parse.urlencode(params) if params else "")
        with urllib.request.urlopen(urllib.request.Request(url, headers=auth), timeout=60) as answer:
            return json.load(answer)

    apps = get("/v1/apps", **{"filter[bundleId]": BUNDLE_ID})["data"]
    if not apps:
        sys.exit("PARAGON was not found in App Store Connect.")
    path = f"/v1/apps/{apps[0]['id']}/betaFeedbackCrashSubmissions"
    try:
        listing = get(path, sort="-createdDate", limit=how_many, include="build",
                      **{"fields[builds]": "version,uploadedDate"})
    except urllib.error.HTTPError:
        listing = get(path, sort="-createdDate", limit=how_many)
    builds = {item["id"]: item.get("attributes", {})
              for item in listing.get("included", []) if item.get("type") == "builds"}
    if not listing["data"]:
        print("No crash reports have been shared through TestFlight.")
        return

    os.makedirs(OUT, mode=0o700, exist_ok=True)
    for submission in listing["data"]:
        attributes = submission.get("attributes", {})
        link = ((submission.get("relationships") or {}).get("build") or {}).get("data") or {}
        attributes["build"] = builds.get(link.get("id"), {}).get("version", "not said")
        try:
            log = get(f"/v1/betaFeedbackCrashSubmissions/{submission['id']}/crashLog")
            text = log["data"]["attributes"].get("logText") or ""
        except urllib.error.HTTPError as problem:
            if problem.code != 404:
                print(f"Apple answered {problem.code} for {submission['id'][:8]}; not saved, try again later.")
                continue
            text = ""  # Apple keeps no log for some reports.
        when = (attributes.get("createdDate") or "unknown")[:19].replace(":", "")
        name = os.path.join(OUT, f"{when}-{submission['id'][:8]}.txt")
        with open(name, "w") as handle:
            handle.write(json.dumps(attributes, indent=2) + "\n\n" + (text or "(no crash log from Apple)") + "\n")
        print(name)


if __name__ == "__main__":
    main()
