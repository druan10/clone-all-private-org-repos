#!/bin/bash
# running: ./clone-org-repos.sh orgname
ORG="$1"
DEST="./$ORG"
mkdir -p "$DEST"

read -sp "GitHub token (input hidden): " TOKEN
echo

PAGE=1
while true; do
    REPOS=$(curl -s -H "Authorization: token $TOKEN" \
        "https://api.github.com/orgs/$ORG/repos?per_page=100&page=$PAGE&type=all" \
        | grep '"name":' | sed -E 's/.*"name": *"([^"]+)".*/\1/')

    [ -z "$REPOS" ] && break

    echo "$REPOS" | while read -r repo; do
        if [ -d "$DEST/$repo" ]; then
            echo "Already exists, skipping: $repo"
        else
            echo "Cloning: $repo"
            git clone "https://$TOKEN@github.com/$ORG/$repo.git" "$DEST/$repo"
        fi
    done

    PAGE=$((PAGE+1))
done