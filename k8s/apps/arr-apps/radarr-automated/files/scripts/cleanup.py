#!/usr/bin/python

import os
import requests
from arrapi import RadarrAPI

# Configuration (from environment, injected by the kubernetes CronJob)
radarr_api_key = os.environ["RADARR_API_KEY"]
radarr_url = os.environ["RADARR_URL"]
hc_id_radarr_cleanup = os.environ["HC_PING_TOKEN_CLEANUP"]

# Send start ping
requests.post(f"https://hc-ping.com/{hc_id_radarr_cleanup}/start", data="radarr_automated")

try:
    # Connect to Radarr
    radarr = RadarrAPI(radarr_url, radarr_api_key)

    # Fetch all movies
    movies = radarr.all_movies()

    required_tags = { "inactive", "pmm" }

    # Filter movies: containing tags only ['inactive', 'pmm']
    to_delete = [
        m for m in movies
        if not m.hasFile and {t.label for t in m.tags} == required_tags
    ]


    # Log results
    print("=============================")
    print(f"Number of movies to delete: {len(to_delete)}")
    print("Titles to delete:")
    titles = [f"{m.added.isoformat()} {m.title}" for m in to_delete]
    for title in titles:
        print(title)
    print("=============================")

    # If there are movies to delete, perform the bulk update
    if to_delete:
        ids_not_found = radarr.delete_multiple_movies([m.tmdbId for m in to_delete], deleteFiles=True, addImportExclusion=False)
        response = "\n".join(titles)
    else:
        response = "No movies matched the criteria."

    # Log end status
    requests.post(f"https://hc-ping.com/{hc_id_radarr_cleanup}/0", data=str(response))

except Exception as e:
    # Log failure
    requests.post(f"https://hc-ping.com/{hc_id_radarr_cleanup}/1", data=str(e))
    raise
