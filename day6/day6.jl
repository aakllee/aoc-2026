using StatsBase: countmap

"Counts number of links for each number in iin."
function countlinks(iin)
    numlinks = Dict{Int, Int}()
    for ns in iin
        head = ns[1]
        tail = ns[2:end]
        addlink(numlinks, head, length(tail))
        for i = 1:length(tail)
            addlink(numlinks, tail[i], 1)
        end
    end
    return numlinks
end
function addlink(d,k,v)
    if haskey(d,k)
        d[k] += v
    else
        d[k] = v
    end
end

"Finds the centre number."
function findcentre(iin)
    length(iin) <= 1 && return iin

    # Count links. Remove any elements with <4 links (the edges).
    cg = countlinks(iin)
    nums = filter(((k,v),) -> v == 4, cg) |> Dict
    # Remove lines where head in nums. 
    iinr = [iin[i] for i in 1:length(iin)
                if iin[i][1] in keys(nums)]
    # Remove nums from tails.
    iinrl = [[iinl[i] for i in 1:length(iinl)
                  if iinl[i] in keys(nums)]
             for iinl in iinr]
    
    # Recurse until there is only one element left (the centre).
    return findcentre(iinrl)
end

# TODO
"Makes a grid from the input."
function makegrid(iin)
    cg = countlinks(iin)
    # Find edges. 
    nums = filter(((k,v),) -> v < 4, cg) |> Dict
    iinr = [iin[i] for i in 1:length(iin)
                   if iin[i][1] in keys(nums)]
    @show iinrl = [[iinl[i] for i in 1:length(iinl)
                    if iinl[i] in keys(nums)]
               for iinl in iinr]
    # Create a singly-linked loop.
    linkloop = vcat([
        if length(links) > 2
            # [sort(links)[i:i+1] for i in 1:length(links)-1]
            [[links[1], links[i]] for i in 2:length(links)]
        else
            [links]
        end for links in iinrl]...) .|> sort
    # Merge links.
    arr = linkloop[1]
    for link in linkloop[2:end]
        
    end
end

strin = readlines("day6.txt")
iin = [parse.(Int, split(sstr, x -> x == '-' || x == ',')) for sstr in strin]

teststr = readlines("test.txt")
testiin = [parse.(Int, split(sstr, x -> x == '-' || x == ',')) for sstr in teststr]
