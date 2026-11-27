#!/bin/sh
# Builds Bot Warfare 2.4.1-XenonSE for CodXe (Modern Warfare 3, Xbox 360, TU24).
# - compiles scripts/bot_warfare.gsc (the entry script) with gsc-tool 1.4.10 (-m comp -g iw5 -s xb2);
# - takes Bot Warfare's own scripts as the compiled scripts of the 2.4.1-xenon port (xenonse/xenon-bin, unchanged,
#   checked against SHA256SUMS.txt);
# - checks that the compiled entry script has no vector constant (tools/check_vectors.py, tools/fix_vectors.py
#   --check; see the README, Fixes);
# - links all of them into mod.ff with the OpenAssetTools Linker (game IW5Xenon) and checks the Unlinker's listing;
# - writes xenonse/package/mod.ff and a folder ready to copy to the console, xenonse/out/mods/bot_warfare
#   (mod.ff and scriptdata: bot names, clan tags, waypoints).
# Usage: sh xenonse/build.sh <gsc-tool.exe> <OpenAssetTools bin folder (Linker.exe, Unlinker.exe)>
# Needs sh, sha256sum and Python 3.
set -e
X=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$X/.." && pwd)
G=${1:?gsc-tool.exe}
B=${2:?OpenAssetTools bin folder}
M=bot_warfare
O=$X/out
(cd $X/xenon-bin && sha256sum -c SHA256SUMS.txt > /dev/null)
rm -rf $O/comp $O/assets $O/zone $O/mods
mkdir -p $O/comp/scripts $O/assets/scripts $O/zone $O/mods/$M/scriptdata/waypoints
cp $R/scripts/$M.gsc $O/comp/scripts/
(cd $O/comp && "$G" -m comp -g iw5 -s xb2 scripts/$M.gsc) > $O/gsc-tool.log 2>&1
if grep -q 'ERROR' $O/gsc-tool.log; then grep 'ERROR' $O/gsc-tool.log; exit 1; fi
cp $O/comp/compiled/iw5/$M.gscbin $O/assets/scripts/$M.gscbin
python -I $X/tools/check_vectors.py "$G" $O/assets/scripts/$M.gscbin
python -I $X/tools/fix_vectors.py --check "$G" $O/assets/scripts/$M.gscbin
cp -r $X/xenon-bin/maps $O/assets/
"$B/Linker.exe" --log-file $O/linker.log --base-folder $O/assets --asset-search-path $O/assets \
  --source-search-path $X/zone_source --output-folder $O/zone mod > /dev/null
"$B/Unlinker.exe" --list $O/zone/mod.ff > $O/list.log 2>&1
grep '^scriptfile,' $X/zone_source/mod.zone | sed 's/^scriptfile,//' | while read n; do
  grep -q "^scriptfile, $n\$" $O/list.log || { echo "missing in mod.ff: $n"; exit 1; }
done
mkdir -p $X/package
cp $O/zone/mod.ff $X/package/mod.ff
cp $O/zone/mod.ff $O/mods/$M/mod.ff
cp $R/scriptdata/botnames.txt $R/scriptdata/clantags.txt $O/mods/$M/scriptdata/
cp $R/scriptdata/waypoints/*_wp.csv $O/mods/$M/scriptdata/waypoints/
python -I $X/tools/sizes.py $O/assets $X/package/mod.ff
