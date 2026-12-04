function findvalidrepstr(repstrs)
    isempty(repstrs) && return false
    cachstr = repeat('?', length(repstrs[1])) |> collect

    for repstr in repstrs              # Check each candidate substring. 
        for (i,c) in enumerate(repstr) # Check each character matches. 
            if cachstr[i] == '?'
                cachstr[i] = c         # If previous was '?', assign value. 
            elseif c != '?' && cachstr[i] != c
                return false           # Mismatch, short circuit return. 
            end
        end
    end
    return String(cachstr)             # All consistent, return candidate. 
end

function findmininstr(code, N)
    L = length(code)

    # Generate candidate substrings to repeat. 
    rem = mod(L, N) 
    termrepstr = code[end-rem+1:end]               # Tail substring may be smaller. 
    repstrs = [code[i:i+N-1] for i in 1:N:(L-rem)] # Split at every Nth char. 
    if !isempty(termrepstr)
        repstrs = [repstrs..., termrepstr]         # Append tail substring. 
    end

    # Find a valid candidate substring to repeat. If none, recurse.
    repstr = findvalidrepstr(repstrs)
    repstr == false && return findmininstr(code, N+1)
    
    return length(repstr)
end

findmininstr(code) = findmininstr(code, 1)

barcodes = readlines("day4.txt")
@show part1 = sum(map(findmininstr, barcodes))
@show part2 = sum(findmininstr, [*(barcodes...)])
