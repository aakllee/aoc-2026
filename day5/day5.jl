"Converts input in base 10 to base 8."
function oct(x)
    x < 8 && return x
    n = log(x)/log(8) |> floor |> Int
    return 10^n * div(x, 8^n) + oct(mod(x, 8^n)) |> Int
end

"Removes rightmost digit."
function bksp(x)
    return x / 10 |> floor |> Int
end

"Appends instr to x. Assumes x is one digit."
function appx(instr, x)
    iinstr = parse(Int, instr)
    return x == 0 ? iinstr : x*10 + iinstr |> Int
end

"Executes instruction instr on value x."
function runinstr1(instr, x)
    isempty(instr)  && return x
    instr == "oct"  && return oct(x)
    instr == "bksp" && return bksp(x)
    instr[1] == '*' && return x * parse(Int, instr[2:end])
    instr[1] == '/' && return x / parse(Int, instr[2:end]) |> floor |> Int
    contains(instr, "->") && return let s=split(instr, "->")
        parse(Int, replace(string(x), first(s)=>last(s)))
    end
    return appx(instr, x)
end

"Runs instruction, but does nothing if resulting number of digits > digits."
function runinstr(instr, x; digits = 4)
    cand = runinstr1(instr, x)
    if log10(cand) >= digits
        return x
    end
    return cand
end

"Executes multiple instructions."
runinstrs(instrs) = runinstrs(instrs, 0)
runinstrs(instrs, x) = if length(instrs) == 1
    runinstr(instrs[1], x)
else
    runinstrs(instrs[2:end], runinstr(instrs[1], x))
end

function part1(instrs, N)
    linstr = length(instrs)
    # For each potential number of instructions up to max. 
    map(1:N) do i 
        # Get every combination of instruction. 
        idxs = Iterators.product(repeat([1:linstr], i)...)
        
        # Execute them
        runinstrs.([getindex.(Ref(instrs), idx) for idx in idxs])
    end
end

function part2(instrs)
    unums = Set(0) # Set of all unique numbers.
    runums = [0]   # Array of new numbers not found in last pass.
    while(true)
        res = vcat([runinstr.(instrs, n) for n in runums]...) # Run instrs on new nums.
        runums = [el for el in res if !(el in unums)]         # Assign new results as new nums.
        isempty(runums) && return unums                       # If no new results, return. 
        push!(unums, runums...)                               # Else add new results to set. 
    end
end

instrs = split(readline("day5.txt"), ' ') .|> x->x[2:end-1]

@show vcat(vec.(part1(instrs, 3))...) |> unique |> sum
@show part2(instrs) |> sum
