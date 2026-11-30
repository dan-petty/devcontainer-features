#!/usr/bin/env bash
# The shards of the scenarios of a Feature. The CLI runs the scenarios one after the other,
# so the test-scenarios jobs of test-pr.yaml and test-all.yaml divide them between jobs.
#
#   scenario-shards.sh list                Prints the line shards=<list> for GITHUB_OUTPUT. The
#                                          matrix of a test-scenarios job reads this list.
#   scenario-shards.sh keep <id> <shard>   Keeps only the scenarios of <shard> in
#                                          test/<id>/scenarios.json.
#
# Scenarios with equal "features" stay in one shard, because they can use the same layers of
# the Docker build cache. --filter of the CLI takes one part of one name, so keep edits the
# file. A shard of a Feature with one group of scenarios can have no scenario.
set -euo pipefail

# The numbers from 0 with no gap.
shards='[0, 1]'

case "${1-}" in
    list)
        echo "shards=$shards"
        ;;
    keep)
        file="test/$2/scenarios.json"
        if [ -f "$file" ]; then
            kept=$(jq --argjson shard "$3" --argjson shards "$shards" \
                'to_entries | group_by(.value.features) | [.[range($shard; length; $shards | length)][]] | from_entries' \
                "$file")
            printf '%s\n' "$kept" > "$file"
            jq -r '"Scenarios of this shard: " + (keys_unsorted | join(" "))' "$file"
        fi
        ;;
    *)
        echo "usage: $0 list | keep <feature-id> <shard>" >&2
        exit 2
        ;;
esac
