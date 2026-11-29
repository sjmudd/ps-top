#!/bin/sh
#
# Run Super-Linter locally, as the Super-Linter job in
# .github/workflows/super-linter.yml does: the same version and settings.
# If the two drift apart, bring them back in line, in whichever direction
# makes more sense.
#
# Lints the committed files (git ls-tree HEAD) as they are on disk:
# uncommitted edits to them are linted, untracked files are not. Reports
# only: no file is changed.

# CI pins super-linter/super-linter by the commit of this tag.
IMAGE="ghcr.io/super-linter/super-linter:v9.0.0"

TOP=$(git rev-parse --show-toplevel) || exit
# In a worktree .git is a file pointing to the main repository's git
# directory: mount that too, at its own path.
GIT_COMMON=$(git rev-parse --path-format=absolute --git-common-dir) || exit

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
	echo "Pulling $IMAGE..."
	docker pull "$IMAGE" || exit
fi

docker run \
	--rm \
	-e LOG_LEVEL=INFO \
	-e RUN_LOCAL=true \
	-e VALIDATE_ALL_CODEBASE=true \
	-e DEFAULT_BRANCH=master \
	-e VALIDATE_GO=false \
	-e VALIDATE_GO_MODULES=false \
	-e VALIDATE_GO_RELEASER=false \
	-e VALIDATE_GITHUB_ACTIONS_ZIZMOR=false \
	-e VALIDATE_JSCPD=false \
	-e VALIDATE_BIOME_FORMAT=false \
	-e VALIDATE_SQLFLUFF=false \
	-e VALIDATE_NATURAL_LANGUAGE=false \
	-v "$TOP":/tmp/lint \
	-v "$GIT_COMMON":"$GIT_COMMON":ro \
	"$IMAGE"
