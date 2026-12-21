local Mesh = require("mesh")
local Vector3 = require("vector3")
local Vector4 = require("vector4")

local ObjParser = {}

---Returns a table of the segments of Str that appear between the Separator character
---@param Str string
---@param Separator string
---@return string[]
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

---Returns the key of the first occurrence of Value in the table, or nil if none exists
---@param Table table
---@param Value any
---@return any?
function table.key(Table, Value)

    assert(Value, "Value must not be nil.")
    for key, v in pairs(Table) do
    
        if v == Value then
            
            return key

        end

    end

    return nil

end

---Returns a shallow copy of Table
---@param Table table
---@return table
function table.clone(Table)

    local newTable = {}
    for k, v in pairs(Table) do
    
        newTable[k] = v

    end

    return newTable

end

---Returns a table that contains all of the declared vertices in the file and returns a similar table for the vertex normals
---@param FileName string
---@return table<number, number[]>
---@return table<number, number[]>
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
            table.insert(numberParts, tonumber(part))

            ::partContinue::

        end

        -- Add normal/vertex to table
        table.insert(command == "v" and vertices or normals, numberParts)

        
        ::lineContinue::
        lineIndex = lineIndex + 1
        
    end

    return vertices, normals

end

---Returns the outward-facing normal of the triangle
---@param Vertices Vector3[]
---@param VertexNormals Vector3[]
---@return Vector3
local function getTriNormal(Vertices, VertexNormals)
    
    -- Calculate vector perpendicular to edges
    local crossProduct = (Vertices[2] - Vertices[1]):Cross(Vertices[3] - Vertices[1])
    if not(VertexNormals) then
        
        return crossProduct:Unit()

    end

    -- Flip the vector if it is the opposite direction to the vertex normals
    
    local givenNormalsAverage = (1 / 3) * (VertexNormals[1] + VertexNormals[2] + VertexNormals[3])
    local dotProduct = crossProduct:Dot(givenNormalsAverage)
    if dotProduct < 0 then
        
        crossProduct = -crossProduct

    end

    return crossProduct:Unit()

end

-- local function earClippingTriangulate()

print("YABABABABA", string.split("1//3", "/"))

---Returns a table of meshes created from the OBJ file at the given path
---@param FileName string
---@return Mesh[]
function ObjParser.ToMeshes(FileName)

    local createdMeshes = {}

    assert(type(FileName) == "string", "FileName must be a string.")
    local globalVertices, globalNormals = getVerticesAndNormals(FileName)

    local currentMeshName = ""
    local meshVertices = {}
    local meshFaceNormals = {}
    local meshFaceNormalIndices = {}
    local meshFaceVertexIndices = {}

    -- Dictionary that maps the global file-level index of a vertex (the key) to the the mesh-level index of that vertex (the value)
    local globalToMeshVertexIndexMapping = {}
    -- Inverse of the mapping provided by globalToMeshVertexIndexMapping
    local meshToGlobalVertexIndexMapping = {}

    local lineIndex = 1

    -- Instantiates a Mesh from the collected information and clears all of the tables
    local function finishCurrentObject()

        local vertices4d = {}
        for index, vertex3 in pairs(meshVertices) do
        
            table.insert(vertices4d, Vector4.new(unpack(vertex3:GetElements())))

        end

        local newMesh = Mesh.new(
            vertices4d,
            meshFaceVertexIndices,
            meshFaceNormals,
            meshFaceNormalIndices,
            currentMeshName
        )
        
        table.insert(createdMeshes, newMesh)

        meshVertices = {}
        meshFaceNormals = {}
        meshFaceNormalIndices = {}
        meshFaceVertexIndices = {}
        globalToMeshVertexIndexMapping = {}
        meshToGlobalVertexIndexMapping = {}

    end

    for line in io.lines(FileName) do
    
        local parts = string.split(line, " ")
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
            
            local faceVertices = {}
            local faceVertexIndices = {}
            local faceVertexNormals = {}

            -- Add all of the mesh-level vertex indices to the table
            for index = 2, #parts do
            
                local vertexInfo = string.split(parts[index], "/")

                for i, number in pairs(table.clone(vertexInfo)) do
                
                    assert(tonumber(number), "vertexInfo[" .. i .. "] must be a number.")
                    vertexInfo[i] = tonumber(number)

                end

                local positionIndex = tonumber(vertexInfo[1])
                
                -- Check that vertex information contains at least a position

                if positionIndex < 0 then
                    
                    positionIndex = #globalVertices + 1 - positionIndex

                end

                assert(positionIndex and #tostring(positionIndex) > 0, "positionIndex must exist.")
                local vertex = Vector3.new(unpack(globalVertices[positionIndex]))

                -- Add this vertex to the mesh if it hasn't been added already
                if not(globalToMeshVertexIndexMapping[positionIndex]) then
                    
                    globalToMeshVertexIndexMapping[positionIndex] = #meshVertices + 1
                    meshToGlobalVertexIndexMapping[#meshVertices + 1] = positionIndex
                    table.insert(meshVertices, vertex)

                end

                -- If vertex description contains a normal, add it to the face normals table
                local normalIndex = vertexInfo[3]
                if normalIndex then

                    assert(tonumber(vertexInfo[3]), "vertexInfo[3] must be a number.")

                    if normalIndex < 0 then
                        
                        normalIndex = #globalNormals + 1 - normalIndex

                    end

                    table.insert(faceVertexNormals, globalNormals[normalIndex])

                end

                table.insert(faceVertexIndices, globalToMeshVertexIndexMapping[positionIndex])
                faceVertices[vertex] = globalToMeshVertexIndexMapping[positionIndex]
                
            end

            --Fan triangulate the face and add it to the final mesh table
            for faceVertexIndex = 2, #faceVertexIndices - 1 do
            
                local triVertexIndices = {1, faceVertexIndex, faceVertexIndex + 1}
                local triVertices = {}
                local triVertexNormals = {}

                for _, triVertexIndex in pairs(triVertexIndices) do

                    table.insert(triVertices, Vector3.new(unpack(globalVertices[meshToGlobalVertexIndexMapping[faceVertexIndices[triVertexIndex]]])))
                    table.insert(triVertexNormals, Vector3.new(unpack(faceVertexNormals[triVertexIndex])))
                    table.insert(meshFaceVertexIndices, faceVertexIndices[triVertexIndex])

                end

                local triNormal = getTriNormal(triVertices, #triVertexNormals ~= 0 and triVertexNormals or nil)

                -- If the normal already exists in the meshFaceNormals table, use its index
                -- otherwise, add this normal to the meshFaceNormals table and use the new index
                local normalIndex = table.key(meshFaceNormals, triNormal)
                if normalIndex then
                    
                    table.insert(meshFaceNormalIndices, normalIndex)
                    
                else
                    
                    table.insert(meshFaceNormals, triNormal)
                    table.insert(meshFaceNormalIndices, #meshFaceNormals)


                end

            end

        end

        ::lineContinue::
        lineIndex = lineIndex + 1

    end

    finishCurrentObject()

    return createdMeshes

end

return ObjParser