add_search_path /pdk/gpdk045/gsclib045_svt_v4.7/gsclib045/timing /pdk/gpdk045/gsclib045_svt_v4.7/gsclib045/lef -library -both
read_library -liberty -both \
    /pdk/gpdk045/gsclib045_svt_v4.7/gsclib045/timing/fast_vdd1v2_basicCells.lib \
    /pdk/gpdk045/gsclib045_svt_v4.7/gsclib045/timing/slow_vdd1v0_basicCells.lib

