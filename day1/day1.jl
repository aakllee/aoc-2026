using StatsBase
ids = parse.(Int, readlines("day1.txt")) # Read input and parse as Ints. 
idc = StatsBase.countmap(ids)            # Count frequencies.
sidc = sort(collect(idc), by = last)     # Sort (value => freq) pairs by freq. 
@show topthree = sidc[end-2:end]         # Select top 3 (value => freq) pairs.
@show part1 = *(first.(topthree)...)     # Multiply values with top 3 freqs. 
@show botthree = sidc[1:3]               # Select bottom 3 (value => freq) pairs.
@show part2 = *(first.(botthree)...)     # Multiply values with bottom 3 freqs.
