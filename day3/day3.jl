"Checks if all 4 corners are trees."
isasquare(i, j, n, tgrid) = all(((i,j),) -> tgrid[i,j] == '#',
                                [(i, j), (i, j+n), (i+n, j), (i+n, j+n)])

function isasquare(i, j, n, θ, tgrid)
    
end

"Finds all square points of size n from point i,j between east and south inclusive."
function getsquarecoords(i, j, n)
    # Clean edges will occur where pythagoras' theorem returns a whole
    # number for each dx and dy edge.
    
    # For n = 1,
    #  ##,  #.,  #.
    #  ..,  .#,  #.
    # (i,j+n),  (i+n,j+n), (i,j+n)
    # For n = 2,
    #  #.#, #.., #.#, #.., #..
    #  ..., ..#, ..., ..., ...
    #  ..., ..., ..#, .#., #..
    # same as n = 1, with two more:
    # (i+n,j+(n-1)), (i+(n-1),j+n)
    # i.e. all outer points. 
    refpoints1 = [(i+x, i+n) for x = 0:(n+i-1)]
    refpoints2 = [(i+n, i+y) for y = 0:(n+j-1)]
    @show refpoints = Set(vcat(refpoints1, refpoints2))

    # Create squares from reference points
    squares = [
        let dx = x - i, dy = y - j
            nw = (i, j)
            ne = (x, y)
            sw = (i-dy, j-dx)
            se = (i-dy+dx, j-dx+dy)
            [nw, ne, sw, se]
        end for (x,y) in refpoints]

    return squares
end

function countsquares(tgrid)
    squarecount = 0
    for (ind, element) in pairs(tgrid)
        (i, j) = Tuple(ind)
        
        # Count squares to right and down
        for n = 1:minimum(size(tgrid))
            # Skip if no possible squares remaining
            i + n > size(tgrid)[1] && break
            j + n > size(tgrid)[2] && break
            if isasquare(i, j, n, tgrid)
                squarecount += 1
            end
        end
    end
    return squarecount
end

strin = filter(!isempty, readlines("day3.txt"))
teststrin = filter(!isempty, readlines("test.txt"))
testgrid = reduce(vcat, teststrin .|> collect .|> permutedims)
tgrid = reduce(vcat, strin .|> collect .|> permutedims)
@show countsquares(tgrid)
