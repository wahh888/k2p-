#!/bin/bash

# Add OpenClash LuCI package pinned to a verified release commit.
git clone --depth 1 --branch v0.45.87-beta https://github.com/vernesong/OpenClash.git package/luci-app-openclash
test "$(git -C package/luci-app-openclash rev-parse HEAD)" = "$OPENCLASH_COMMIT"
