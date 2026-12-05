using ImageTransformations, Interpolations

"Checks if all 4 corners are trees."
isasquare(i, j, n, tgrid) = all(((i,j),) -> tgrid[i,j] == '#',
                                [(i, j), (i, j+n), (i+n, j), (i+n, j+n)])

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


function shear(tgrid, dx, dy)
    inx,iny = size(tgrid)
    outy = iny + dy*inx
    outx = inx + dx*iny

    z = reshape(collect(repeat('.', outx*outy)), outx, outy)
    @show size(z)

    for (ind, element) in pairs(tgrid)
        (i, j) = Tuple(ind)
        z[i+dx*(j-1),j+dy*(i-1)] = tgrid[i,j]
    end
    return z
end

function countallsquares(tgrid; method = Constant(), fillvalue = 0.0)
    bgrid = float.(tgrid .== '#')

    #= 
    N = 360
    angles = range(0, pi/4, N)

    rbgrids = map(angles) do angle
        imrotate(bgrid, angle, axes(bgrid);
                 method, fillvalue) .|> ceil .|> Bool
    end |> unique

    rtgrids = let rtgrid = reshape(collect(repeat('.', length(tgrid))), size(tgrid))
        [copy(rtgrid) for _ = 1:length(rbgrids)]
    end

    for i = 1:length(rtgrids)
        rtgrids[i][rbgrids[i]] .= '#'
    end
    =#

    
    return map(countsquares, rtgrids) |> sum
end

strin = filter(!isempty, readlines("day3.txt"))
teststrin = filter(!isempty, readlines("test.txt"))
testgrid = reduce(vcat, teststrin .|> collect .|> permutedims)
tgrid = reduce(vcat, strin .|> collect .|> permutedims)
@show countsquares(tgrid)
