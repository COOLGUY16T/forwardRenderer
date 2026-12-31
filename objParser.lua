local Mesh = require("mesh")
local Triangle2D = require("triangle2d")
local Vector2 = require("vector2")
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

--- Returns true if any of the points in Points lie inside Triangle
---@param Triangle Triangle2D
---@param Points Vector3[]
---@return boolean
local function triangleContainsPoints(Triangle, Points)

    for _, point in pairs(Points) do
    
        if point == Triangle.Vertex1 or point == Triangle.Vertex2 or point == Triangle.Vertex3 then

           goto continue

        end

        if Triangle:IsInTriangle(point.X, point.Y) then
            
            return true

        end

        ::continue::

    end

    return false

end

--- Returns the signed area of the polygon with the given Vertices. Returns a negative area for polygons with a clockwise winding order
---@param Vertices Vector3[] | Vector2[]
local function calculateSignedArea(Vertices)

    local sum = 0
    for index, vertex in pairs(Vertices) do
    
        local nextVertex = Vertices[index % #Vertices + 1]
        sum = sum + vertex:Cross(nextVertex)

    end

    return sum

end

--- Returns the sum of all of the elements of List
---@param List table
local function sum(List)

    local sum = List[1]

    if #List > 1 then

        for i = 2, #List do
        
            sum = sum + List[i]

        end

    end

    return sum

end

--- Approximates a plane that goes through every vertex in Vertices and returns the normal of this plane and a function that projects a given point onto the plane
---@param Vertices Vector3[]
---@return Vector3, fun(Vector3): Vector3
local function getPlaneProjector(Vertices)

    assert(#Vertices >= 3, "The length of Vertices must be greater than or equal to 3.")

    local averageNormal = Vector3.new(0, 0, 0)
    local firstVertex = Vertices[1]
    assert(firstVertex == firstVertex, "Vertices[1] must not contain NaN components")

    --Calculate normal of plane
    for index = 2, #Vertices do
    
        local nextIndex = index % #Vertices + 1
        local thisVertex = Vertices[index]
        local nextVertex = Vertices[nextIndex]
        assert(thisVertex == thisVertex, "Vertices[" .. index .. "] must not contain NaN components")

        local normal = (thisVertex - firstVertex):Cross(nextVertex - thisVertex)
        averageNormal = averageNormal + normal

    end

    --Calculate average of Vertices
    averageNormal = averageNormal:Unit()
    local pointInPlane = sum(Vertices) * (1 / #Vertices)
    assert(pointInPlane == pointInPlane, "pointInPlane must not contain NaN components")
    
    return averageNormal, function(Point)

        return Point + (averageNormal:Dot(pointInPlane - Point)) * averageNormal

    end

end

--- Returns basis vectors of a 2D coordinate system that lies in a plane that is perpendicular to Normal
---@param Normal Vector3
---@return Vector3, Vector3
local function getPlaneBasisVectors(Normal)

    assert(Normal == Normal, "Normal must not contain NaN components")
    Normal = Normal:Unit()
    local referenceOptions = {Vector3.new(1, 0, 0), Vector3.new(0, 1, 0)}

    --Choose the most perpendicular reference
    local dot1 = referenceOptions[1]:Dot(Normal)
    local dot2 = referenceOptions[2]:Dot(Normal)
    local reference = math.abs(dot1) < math.abs(dot2) and referenceOptions[1] or referenceOptions[2]

    local basis1 = Normal:Cross(reference)
    local basis2 = Normal:Cross(basis1)
    
    return basis1:Unit(), basis2:Unit()

end

--- Returns Point expressed as a 2D coordinate in the coordinate system with the given basis vectors
---@param BasisHorizontal Vector3
---@param BasisVertical Vector3
---@param Point Vector3
---@return Vector2
local function mapPointTo2dPlane(BasisHorizontal, BasisVertical, Point)

    assert(BasisHorizontal:IsNotZero(), "BasisHorizontal must not be the 0 vector.")
    assert(BasisVertical:IsNotZero(), "BasisVertical must not be the 0 vector.")
    return Vector2.new(BasisHorizontal:Dot(Point), BasisVertical:Dot(Point))

end

---Triangulates a polygon using ear clipping. Returns a list of tables that each represent a triangle and contain the vertex indices of the vertices of the triangle
---@param Vertices Vector3[]
---@return number[]
local function earClippingTriangulate(Vertices)

    --Project vertices onto a 2D plane
    local normal, planeProjector = getPlaneProjector(Vertices)
    local basisHorizontal, basisVertical = getPlaneBasisVectors(normal)
    
    local vertices2d = {}
    for _, vertex in pairs(Vertices) do
    
        local vertex2d = mapPointTo2dPlane(basisHorizontal, basisVertical, vertex)
        table.insert(vertices2d, vertex2d)

    end

    local triangles = {}
    local area = calculateSignedArea(vertices2d)
    local vertexToIndexMapping = {}

    for index, vertex in pairs(vertices2d) do
    
        vertexToIndexMapping[vertex] = index

    end

    print("Area", area)
    print(unpack(vertices2d))
    print("START")

    while #vertices2d > 3 do

        local newVertices = {}
        
        for index, middleVertex in pairs(vertices2d) do
        
            local isEar
            local previousVertex = vertices2d[(index - 2) % #vertices2d + 1]
            local nextVertex = vertices2d[index % #vertices2d + 1]
            local triangle = Triangle2D.new(previousVertex, middleVertex, nextVertex)
            local cross = triangle.VectorAB:Cross(-triangle.VectorCA)
            print(triangle.Vertex1, triangle.Vertex2, triangle.Vertex3, triangle.VectorAB:Cross(-triangle.VectorCA))
            if math.abs(cross) < 0.0001 then
                
                print("collinear")
                --Vertices are collinear, so remove middleVertex from polygon
                goto continue

            end
            
            if area > 0 and cross < 0 or area < 0 and cross > 0 then
                
                print("concave no ear")
                --Vertex is concave, so leave middleVertex in polygon
                table.insert(newVertices, middleVertex)
                goto continue

            end

            --Vertex is convex, so check if any other vertices are contained in the triangle
            isEar = not(triangleContainsPoints(triangle, vertices2d))
            if not(isEar) then
                
                print("contains no ear")
                table.insert(newVertices, middleVertex)
                goto continue

            end

            print("ear")
            --Ear found, so clip it and record the triangle
            table.insert(triangles, {vertexToIndexMapping[previousVertex], vertexToIndexMapping[middleVertex], vertexToIndexMapping[nextVertex]})

            --Add the vertices that haven't been examined in this iteration to the new polygon
            for otherIndex, vertex in pairs(vertices2d) do
            
                if otherIndex > index then
                    
                    table.insert(newVertices, vertex)

                end

            end

            ::continue::

            if isEar then
                
                break

            end

        end

        print("new", #newVertices)

        vertices2d = newVertices

    end

    if #vertices2d == 3 then

        table.insert(triangles, {vertexToIndexMapping[vertices2d[1]], vertexToIndexMapping[vertices2d[2]], vertexToIndexMapping[vertices2d[3]]})

    end

    print("tris", unpack(triangles))

    print("---")

    return triangles

end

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

            local triangles
            do
            
                local faceVertices = {}
                for _, index in pairs(faceVertexIndices) do
                
                    table.insert(faceVertices, meshVertices[index])

                end
                triangles = earClippingTriangulate(faceVertices)

            end

            --Add the triangles to the final mesh table
            for _, triVertexIndices in pairs(triangles) do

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