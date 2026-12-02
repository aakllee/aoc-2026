using StatsBase: countmap

"Returns distance from cursor to travel to reach c on tape."
function getdis(c, cursor, tape)
    dis = findfirst(c, tape) - mod(cursor, length(tape))
    return dis < 1 ? dis + length(tape) : dis
end

function part1(program, tape, cursor0)
    cursor = cursor0
    for c = program[:] # For each char in program.
        cursor += getdis(c, cursor, tape)
    end
    return cursor - cursor0
end

function part2(program, tape, cursor0)
    cursor = cursor0
    ccs = countmap(program) # Count each char in program.
    while any(>(0), values(ccs)) # While any char is available.
        # Calculate distance for each char. 
        diss = [c => getdis(c, cursor, tape) for (c,v) in ccs]
        sdiss = sort(diss; by = last)
        # Filter by which are still available. 
        sdissf = filter(((c,v),) -> ccs[c] > 0, sdiss)
        # Add max to cursor and subtract from pool. 
        ccs[first(sdissf[end])] -= 1
        cursor += last(sdissf[end])
    end
    return cursor - cursor0
end

program = readline("day2.txt")
tape = "roygbv"
cursor0 = 1
@show part1(program, tape, cursor0)
@show part2(program, tape, cursor0)
