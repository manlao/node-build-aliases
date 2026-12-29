#!/usr/bin/env bash

resolve_versions() {
  if nodenv commands | grep "update-version-defs" 1>/dev/null 2>&1; then
    NODE_BUILD_DEFINITIONS="$NODE_BUILD_DEFINITIONS:$(nodenv aliases --plugin_definitions_path)"
    export NODE_BUILD_DEFINITIONS
  fi

  if [ -f "$(nodenv aliases --aliases_path)/$DEFINITION" ]; then
    VERSION_NAME=$(nodenv aliases --resolve_definition "$DEFINITION")
    export VERSION_NAME
    export PREFIX="$NODENV_ROOT/versions/$VERSION_NAME"
    export DEFINITION="$VERSION_NAME"

    if [ -d "$PREFIX" ] && [ -d "${PREFIX}/bin" ]; then
      if [ -z "$FORCE" ] && [ -z "$SKIP_EXISTING" ]; then
        echo "nodenv: $PREFIX already exists" >&2
        read -rp "continue with installation? (y/N) "

        case "$REPLY" in
          y* | Y* )
            ;;
          * )
            exit 1 ;;
        esac
      elif [ -n "$SKIP_EXISTING" ]; then
        nodenv aliases --link_installed_aliases "$VERSION_NAME"
        exit 0
      fi
    fi
  fi
}

alias_versions() {
  if [ "$STATUS" -eq 0 ] && [ -n "$VERSION_NAME" ]; then
    if [ -f "$(nodenv aliases --definitions_path)/$VERSION_NAME" ] || [ -f "$(nodenv aliases --plugin_definitions_path)/$VERSION_NAME" ]; then
      nodenv aliases --link_installed_aliases "$VERSION_NAME"
    fi
  fi
}

before_install resolve_versions

after_install alias_versions
