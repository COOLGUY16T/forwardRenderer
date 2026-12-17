local Mesh = require("mesh")
local Vector3 = require("Vector3")

local ObjParser = {}

--Returns a table of the segments of Str that appear between the Separator character
function string.split(Str, Separator)

    assert(type(Str) == "string", "Str must be a string.")
    assert(type(Separator) == "string", "Separator must be a string.")
    
    local searchStart = 1
    local segments = {}
    local separatorIndex = string.find(Str, Separator, searchStart)
    
    while separatorIndex do
    
        local segment = string.sub(Str, searchStart, separatorIndex - 1)
        searchStart = searchStart + math.max(#Separator, 1) + #segment
        table.insert(segments, segment)
        separatorIndex = string.find(Str, Separator, searchStart)

    end

    table.insert(segments, string.sub(Str, searchStart, -1))

    return segments

end

--Returns the key of the first occurrence of Value in the table, or nil if none exists
function table.key(Value)

    assert(Value, "Value must not be nil.")
    for key, v in pairs(Value) do
    
        if v == Value then
            
            return key

        end

    end

    return nil

end

--Returns a table that contains all of the declared vertices in the file and returns a similar table for the vertex normals
local function getVerticesAndNormals(FileName)

    local lineIndex = 1
    local vertices = {}
    local normals = {}

    for line in io.lines(FileName) do
    
        local parts = string.split(line, " ")
        local numberParts = {}
        local command = parts[1]

        if command ~= "v" and command ~= "vn"  then
            
            goto lineContinue

        end

        -- Create table for normal/vertex
        for partIndex, part in pairs(parts) do
        
            if partIndex == 1 then
                
                goto partContinue

            end

            assert(tonumber(part), "Component " .. (partIndex - 1) .. " of " .. command .. " on line " .. lineIndex .. " in " .. FileName .. " is not a number.")
            table.insert(numberParts, tonumberpart)

            ::partContinue::

        end

        -- Add normal/vertex to table
        table.insert(command == "v" and vertices or normals, numberParts)

        
        ::lineContinue::
        lineIndex = lineIndex + 1
        
    end

    return vertices, normals

end

local function getTriNormal(Vertices, VertexNormals)

    

end

--Returns a table of meshes created from the OBJ file at the given path
function ObjParser.ToMeshes(FileName)

    assert(type(FileName) == "string", "FileName must be a string.")
    local globalVertices, globalNormals = getVerticesAndNormals(FileName)
    local currentMeshName = ""
    local meshVertices = {}
    local meshFaceNormals = {}
    local meshFaceVertexIndices = {}

    -- Dictionary that maps the global file-level index of a vertex (the key) to the the mesh-level index of that vertex (the value)
    local globalToMeshVertexIndexMapping = {}
    -- Inverse of the mapping provided by globalToMeshVertexIndexMapping
    local fileToGlobalVertexIndexMapping = {}

    local lineIndex = 1

    local function finishCurrentObject()



    end

    for line in io.lines(FileName) do
    
        local parts = string.split(line)
        local command = parts[1]
        
        -- Skip comments
        if command == "#" then
            
            goto lineContinue

        end

        -- If this is the first object declaration, prepare for it, or finish handling the current object and prepare for the next one
        if command == "o" and currentMeshName == "" then
            
            currentMeshName = parts[2]

        elseif command == "o" then
            
            finishCurrentObject()
            currentMeshName = parts[2]

        end

         --Forbid face declaration before mesh declaration
        assert(command ~= "f" or #currentMeshName > 0, "Face declaration on line " .. lineIndex .. " in " .. FileName .. " comes before an object has been declared.")

        if command == "f" then
            
            local faceVertexIndices = {}
            local faceVertexNormals = {}

            -- Add all of the mesh-level vertex indices to the table
            for index = 2, #parts do
            
                local vertexInfo = string.split(parts[index], "/")
                local positionIndex = vertexInfo[1]

                -- Check that vertex information contains at least a position
                assert(positionIndex and #positionIndex > 0, "positionIndex must exist.")
                
                -- Add this vertex to the mesh if it hasn't been added already
                if not(globalToMeshVertexIndexMapping[positionIndex]) then
                    
                    table.insert(meshVertices, globalVertices[positionIndex])
                    globalToMeshVertexIndexMapping[positionIndex] = #meshVertices
                    fileToGlobalVertexIndexMapping[#meshVertices] = positionIndex
                    table.insert(meshVertices, Vector3.new(unpack(globalVertices[positionIndex])))

                end

                if vertexInfo[3] then

                    assert(tonumber(vertexInfo[3]), "vertexInfo[3] must be a number.")
                    faceVertexNormals[globalToMeshVertexIndexMapping[positionIndex]] = globalNormals[vertexInfo[3]]

                end

                table.insert(faceVertexIndices, globalToMeshVertexIndexMapping[positionIndex])

            end

            --Fan triangulate the face and add it to the final mesh table
            for index = 2, #faceVertexIndices - 1 do
            
                local triVertexIndices = {1, index, index + 1}
                local triVertices = {}
                local triVertexNormals = {}

                for _, meshVertexIndex in pairs(triVertexIndices) do
                
                    table.insert(triVertices, globalVertices[fileToGlobalVertexIndexMapping[meshVertexIndex]])
                    table.insert(triVertexNormals, faceVertexNormals[meshVertexIndex])

                end

                local triNormal = getTriNormal(triVertices, #triVertexNormals ~= 0 and triVertexNormals or nil)

            end

        end

        ::lineContinue::
        lineIndex = lineIndex + 1

    end

end

return ObjParser