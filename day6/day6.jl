using StatsBase: countmap

"Counts number of links for each number in iin."
function countlinks(iin)
    numlinks = Dict{Int, Int}()
    for ns in iin
        head = ns[1]
        tail = ns[2:end]
        addlink!(numlinks, head, length(tail))
        for i = 1:length(tail)
            addlink!(numlinks, tail[i], 1)
        end
    end
    return numlinks
end
function addlink!(d,k,v)
    if haskey(d,k)
        d[k] += v
    else
        d[k] = v
    end
end

"Finds the centre number, by recursively removing the outer edges."
function findcentre(iin)
    length(iin) <= 1 && return iin

    # Recurse until there is only one element left (the centre).
    return findcentre(removeouter(iin))
end

"Removes the outer edge of the grid."
function removeouter(iin)
    # Count links. Remove any elements with <4 links (the edges).
    cg = countlinks(iin)
    nums = filter(((k,v),) -> v == 4, cg) |> Dict
    # Remove lines where head in nums. 
    iinr = [iin[i] for i in 1:length(iin)
                if iin[i][1] in keys(nums)]
    # Remove nums from tails.
    return [[iinl[i] for i in 1:length(iinl)
                 if iinl[i] in keys(nums)]
            for iinl in iinr]
end

"Rotates grid given 3 coords"
function rotategrid(iin; coords = [(47,30), (29, 59), (56, 35)])
end

"Converts input to grid."
function makegrid(iin)
    layers = onion(iin)
    # Need to rotate each layer such that the links line up. So find
    # any two links containing both an outer and outer-1 ID. Then
    # rotate (circshift) and reverse the outer-1 matrix such that it
    # lines up. Repeat on all layers.
    
    # Rotate grid until an outer corner matches up with first index of grid.
    grid = vcat([layers[i].chain for i in 1:(length(layers)-1)], [layers[end]])
    while !(grid[1][1] in layers[1].corners)
        circshift!.(grid[1:end-1], 1)
    end

    # Rotate each layer until corners are aligned. i.e. make first and
    # penultimate element of outer link to last element of inner.
    ninner = grid[1]
    return vcat([ninner], [
        begin
            outer = ninner
            inner = grid[i+1]

            # TODO: use another corner too? Or just values directly
            # next to corner. Only the corner is insufficient for
            # determining orientation.
            
            # Find any links involving the first corner ([1]) of inner.
            # There should be only two of these. 
            oilinks = filter(iin) do x
                x[1] in [outer[2], outer[end]] &&
                    any(xi -> xi in layers[i+1].corners, x[2:end])
            end
            # Remove superfluous elements.
            foilinks = [filter(oilink) do linkv
                            findfirst(==(linkv), oilink) == 1 || linkv in inner
                        end for oilink in oilinks]

            # Sort as [outer, inner]
            toil = [oilink[1] in outer ? oilink : reverse(oilink)
                    for oilink in foilinks]
            @assert toil[1][2] == toil[2][2]

            # Rotate or reverse until corner is aligned. 
            ninner = inner # New inner layer. 
            tog = false # To rotate or reverse.
            while(ninner[1] != toil[1])
                ninner = tog ? circshift(reverse(ninner), 1) : reverse(ninner)
                tog = !tog
            end
            ninner
        end for i = 1:length(grid)-2], [grid[end]])
    
    return vcat([ninner], [
        begin
            outer = ninner 
            couter = filter(x -> !(x in layers[i].corners), outer) # No corners.
            inner = grid[i+1]

            # Find any links involving both layers.
            oilinks = sort(
                filter(iin) do x
                    (x[1] in outer && any(xi -> xi in inner, x[2:end])) ||
                        (x[1] in inner && any(xi -> xi in outer, x[2:end]))
                end, by = length) # Pick shortest links for simplicity.

            # Select first as arbitrary link. Order link as [outer, inner]
            toil = [oilink[1] in outer ? oilink : reverse(oilink)
                    for oilink in oilinks[1:2]]
            @assert(toil[1][1] in outer && toil[1][2] in inner &&
                toil[2][1] in outer && toil[2][2] in inner)
            @show toil

            ninner = inner # New inner layer. 
            tog = false # To rotate or reverse.

            # Rotate or reverse until aligned. Ignore corners. 
            while(findfirst(==(toil[1][1]), couter) != findfirst(==(toil[1][2]), ninner)
                  && findfirst(==(toil[2][1]), couter) != findfirst(==(toil[2][2]), ninner))
                ninner = tog ? circshift(reverse(ninner), 1) : reverse(ninner)
                tog = !tog
            end
            ninner
        end for i = 1:length(grid)-2], [grid[end]])
end

"Unravels layers of grid (like an onion)."
function onion(iin)
    length(iin) <= 1 && return iin
    return vcat([findouter(iin)], onion(removeouter(iin)))
end

# N.B. corners have only 2 links. Edges have 3. Inner have 4. 
"Makes a grid from the input."
function findouter(iin)
    cg = countlinks(iin)
    # Find edges.
    corners = filter(((k,v),) -> v == 2, cg) |> keys
    edges   = filter(((k,v),) -> v < 4,  cg) |> keys
    # Remove heads from inner.
    iinr = [iin[i] for i in 1:length(iin)
                if iin[i][1] in edges]
    # Remove heads from outer tails. 
    iinrl = [[iinl[i] for i in 1:length(iinl)
                  if iinl[i] in edges]
             for iinl in iinr]
    # Remove orphaned heads. 
    iinrlf = filter(x -> length(x) >= 2, iinrl)
    # Create a singly-linked loop.
    chain = vcat([
        if length(links) > 2
            [[links[1], links[i]] for i in 2:length(links)]
        else
            [links]
        end for links in iinrlf]...) .|> sort |> Set |> mergelinks
    return (; chain, corners)
end

function mergelinks(linkloop::Set)
    x = first(linkloop) # Select an arbitrary starting point. 
    chain = x
    delete!(linkloop, x)
    while !isempty(linkloop) # While links left. 
        x = first(filter(v -> v[1] in x || v[2] in x,
                         linkloop)) # Find a link to current chain.
        chain = mergelinks(chain, x) # Add link to chain. 
        delete!(linkloop, x) # Remove link from set.
    end
    return chain[1:end-1] # Last element is first. 
end

"Connects two links"
mergelinks(a, b) = if first(a) == first(b)
    vcat(reverse(a), b[2:end])
elseif last(a) == last(b)
    vcat(a, reverse(b)[2:end])
elseif first(a) == last(b)
    vcat(b, a[2:end]) |> reverse
elseif last(a) == first(b)
    vcat(a, b[2:end])
else
    throw("Links $(a), $(b) unmergeable.")
end

strin = readlines("day6.txt")
iin = [parse.(Int, split(sstr, x -> x == '-' || x == ',')) for sstr in strin]

teststr = readlines("test.txt")
testiin = [parse.(Int, split(sstr, x -> x == '-' || x == ',')) for sstr in teststr]
