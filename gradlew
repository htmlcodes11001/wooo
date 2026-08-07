#!/usr/bin/env bash
set -e

# Minimal gradlew replacement that downloads a specified Gradle distribution
# and executes it. This avoids requiring the Gradle wrapper JAR to be present
# in the repository when CI can't fetch LFS objects.

GRADLE_VERSION="8.4"
GRADLE_DIST="gradle-${GRADLE_VERSION}-bin.zip"
WRAPPER_DIR=".gradle-wrapper"

# If a system gradle is available (or previously installed in PATH), use it
if command -v gradle >/dev/null 2>&1; then
  exec gradle "$@"
fi

# Otherwise download the Gradle distribution into ./.gradle-wrapper
if [ ! -d "$WRAPPER_DIR/gradle-${GRADLE_VERSION}" ]; then
  mkdir -p "$WRAPPER_DIR"
  echo "Downloading Gradle ${GRADLE_VERSION}..."
  wget -q "https://services.gradle.org/distributions/${GRADLE_DIST}" -O "$WRAPPER_DIR/${GRADLE_DIST}"
  unzip -q "$WRAPPER_DIR/${GRADLE_DIST}" -d "$WRAPPER_DIR"
  rm -f "$WRAPPER_DIR/${GRADLE_DIST}"
fi

export GRADLE_HOME="$PWD/${WRAPPER_DIR}/gradle-${GRADLE_VERSION}"
export PATH="$GRADLE_HOME/bin:$PATH"

exec gradle "$@"
