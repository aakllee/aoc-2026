function node_coords(instrs, node)
    node in keys(instrs) || return [0, 0]
    instr = instrs[node]
    instr[1] == "at" && return parse.(Int, split(instr[2], ','))
    instr[1] == "between" && return let A = instr[2], B = instr[4]
        (node_coords(instrs, A) + node_coords(instrs,B)) / 2
    end
    return let delta = parse.(Int, split(instr[1], ','))
        node_coords(instrs, last(instr)) + delta
    end
end

between(A, B) = @. (A + B) / 2

# Get nodes in instructions. 
get_nodes(instrs::Dict) = vcat(
    keys(instrs)..., map(get_nodes, collect(values(instrs)))...) |> unique
# Get nodes in instruction tail. 
get_nodes(instr::Vector) = filter(instr) do part
    !(part in ["is","from", "between", "and", "at"] || ',' in part)
end

function filter_nonsense(instrs)
    nodes = get_nodes(instrs)
    filter(nodes) do node
        !(node in keys(instrs))
    end
end


instrs = map(readlines("day7.txt") .|> split) do line
    first(line) => line[3:end]
end |> Dict

@show node_coords(instrs, "SHOVEL")
@show node_coords(instrs, "X")

