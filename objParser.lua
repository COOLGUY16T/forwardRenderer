local Mesh = require("mesh")

local ObjParser = {}

--Returns a table of the segments of Str that appear between the Separator character
function string.split(Str, Separator)

    local searchStart = 1
    local segments = {}
    local separatorIndex = string.match(Str, Separator, searchStart)

    while separatorIndex do
    
        local segment = string.sub(Str, searchStart, separatorIndex - 1)
        searchStart = searchStart + #Separator
        table.insert(segments, segment)
        separatorIndex = string.match(Str, Separator, searchStart)

    end

    return segments

end

--Returns a table of meshes created from the OBJ file at the given path
function ObjParser.ToMeshes(Path)

    assert(type(Path) == "string", "Path must be a string.")

    for line in io.lines(Path) do
    


    end

end

return ObjParser