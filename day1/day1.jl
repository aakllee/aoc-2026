using StatsBase: countmap
idsc = parse.(Int, readlines("day1.txt")) |> countmap # Read input, parse as Ints, count values.
sidc = sort(collect(idsc), by = last)                 # Sort (value => freq) pairs by freq. 
@show part1 = prod(first, sidc[end-2:end])            # Multiply values with top 3 freqs. 
@show part2 = prod(first, sidc[1:3])                  # Multiply values with bottom 3 freqs.
