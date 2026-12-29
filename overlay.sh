mkdir -p build/cache
# The Swift importer can lose Foundation APIs when the cache is reached via a symlink.
export CLANG_MODULE_CACHE_PATH="$(cd build/cache && pwd -P)"
touch build/empty.map
echo "{\"version\":0,\"roots\":[{\"type\":\"file\",\"name\":\"/Library/Developer/CommandLineTools/usr/include/swift/module.modulemap\",\"external-contents\":\"$PWD/build/empty.map\"}]}" >build/modules.json
compat=(-vfsoverlay "$PWD/build/modules.json" -Xcc -ivfsoverlay -Xcc "$PWD/build/modules.json")
