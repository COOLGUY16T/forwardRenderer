local love = love

local Camera = require("camera")
local Matrix4 = require("matrix4")
local Mesh = require("mesh")
local Triangle2D = require("triangle2d")
local Vector4 = require("vector4")

local imageSizeX = 240
local imageSizeY = 240
local imageData = love.image.newImageData(imageSizeX, imageSizeY)
local image = love.graphics.newImage(imageData)

local viewCam = Camera.new(70, 0.05, 50)
viewCam.Transform = Matrix4.Translation(0, 0, 20) * viewCam.Transform

local cubes = {}

--Applies Sutherland-Hodgman algorithm to clip Polygon against Plane
local function clipPolygonAgainstPlane(Polygon, Plane)

    local clippedPolygon = {}
    local previous = Polygon[#Polygon]
    local previousDistance = Plane(previous)
    local previousInside = previousDistance >= 0

    for _, current in pairs(Polygon) do
    
        local currentDistance = Plane(current)
        local currentInside = currentDistance >= 0

        if currentInside ~= previousInside then
            
            local fraction = previousDistance / (previousDistance - currentDistance)
            local intersection = previous + (current - previous) * fraction
            table.insert(clippedPolygon, intersection)

        end

        if currentInside then
            
            table.insert(clippedPolygon, current)

        end

        previous = current
        previousDistance = currentDistance
        previousInside = currentInside

    end

    return clippedPolygon

end

-- Takes polygon vertices in homogenous clip space and clips them against the unit cube
local function clipPolygonAgainstAllPlanes(Vertices)

    local planes = {
        -- Returns the distances from the given point to the unit planes
        -- Negative outputs mean the point is outside the unit cube, positive means inside
        function(Point) -- Left

            return Point.X + Point.W

        end, function(Point) -- Right

            return Point.W - Point.X

        end, function(Point) -- Bottom

            return Point.Y + Point.W

        end, function(Point) -- Top

            return Point.W - Point.Y

        end, function(Point) -- Near

            return Point.Z + Point.W

        end, function(Point) -- Far

            return Point.W - Point.Z

        end
    }

    local clippedPolygon = Vertices
    for index, plane in pairs(planes) do
    
        clippedPolygon = clipPolygonAgainstPlane(clippedPolygon, plane)

        if #clippedPolygon == 0 then
            
            return {}

        end

    end

    -- print("clipped", unpack(clippedPolygon))

    return clippedPolygon

end

local function viewportTransform(Point)

    return Vector4.new(
        (Point.X + 1) * 0.5 * imageSizeX,
        (1 - Point.Y) * 0.5 * imageSizeY,
        (Point.Z + 1) * 0.5
    )

end

local function worldToPixelPosition(X, Y, Z)

    local projectedX = X / -Z
    local projectedY = (1 - Y) / -Z
    local screenX = (projectedX + 1) / 2 * imageSizeX
    local screenY = (projectedY + 1) / 2 * imageSizeY

    return screenX, screenY

end

function love.load()

    local newCube1 = Mesh.new(
        {
            Vector4.new(-1,  1, -3),
            Vector4.new( 1,  1, -3),
            Vector4.new( 1, -1, -3),
            Vector4.new(-1, -1, -3),

            Vector4.new(-1,  1, -1),
            Vector4.new( 1,  1, -1),
            Vector4.new( 1, -1, -1),
            Vector4.new(-1, -1, -1)
        },
        {
            1, 2, 3, --Front 1
            3, 4, 1, --Font 2
            5, 6, 7, --Back 1
            7, 8, 5, --Back 2
            1, 2, 6, --Top 1
            6, 5, 1, --Top 2
            3, 4, 8, --Bottom 1
            8, 7, 3, --Bottom 2
            1, 5, 8, --Left 1
            8, 4, 1, --Left 2
            2, 6, 7, --Right 1
            7, 3, 2 --Right 2
        }
    )
    
    local newCube2 = Mesh.new(
        {
            Vector4.new(-1,  1, -8),
            Vector4.new( 1,  1, -8),
            Vector4.new( 1, -1, -8),
            Vector4.new(-1, -1, -8),

            Vector4.new(-1,  1, -7),
            Vector4.new( 1,  1, -7),
            Vector4.new( 1, -1, -7),
            Vector4.new(-1, -1, -7),
        },
        {
            1, 2, 3, --Front 1
            3, 4, 1, --Font 2
            5, 6, 7, --Back 1
            7, 8, 5, --Back 2
            1, 2, 6, --Top 1
            6, 5, 1, --Top 2
            3, 4, 8, --Bottom 1
            8, 7, 3, --Bottom 2
            1, 5, 8, --Left 1
            8, 4, 1, --Left 2
            2, 6, 7, --Right 1
            7, 3, 2 --Right 2
        }
    )

    table.insert(cubes, newCube1)
    table.insert(cubes, newCube2)

end

local rotate = Matrix4.Rotation(0, math.rad(1), 0)

local function renderFrame()

    imageData = love.image.newImageData(imageSizeX, imageSizeY)

    local inverseTransform = viewCam.Transform:InverseTransform()
    local projectionMatrix = viewCam:ProjectionMatrix()

    local depthBuffer = {}
    for i = 1, imageSizeX * imageSizeY do

        depthBuffer[i] = math.huge

    end

    for cubeIndex, cube in ipairs(cubes) do

        local transformedVertices = cube:GetTransformedVertices()
        local allFacesScreenSpaceVertices = {}
        
        for _, face in pairs(cube.Faces) do
            
            local faceScreenSpaceVertices = {}
            table.insert(allFacesScreenSpaceVertices, faceScreenSpaceVertices)

            for vertexIndex = 2, #face - 1 do

                local triVertices = {
                    transformedVertices[face[1]],
                    transformedVertices[face[vertexIndex]],
                    transformedVertices[face[vertexIndex + 1]],
                }

                local cameraSpaceVertices = {}
                
                for index, vertex in pairs(triVertices) do
                
                    cameraSpaceVertices[index] = inverseTransform * vertex

                end

                local clipSpaceVertices = {}

                for index, vertex in pairs(cameraSpaceVertices) do
                
                    clipSpaceVertices[index] = projectionMatrix * vertex

                end

                local clippedPolygon = clipPolygonAgainstAllPlanes(clipSpaceVertices)
                local screenSpaceVertices = {}
                for index, vertex in pairs(clippedPolygon) do
                
                    local normalised = vertex:WDivide()
                    screenSpaceVertices[index] = viewportTransform(normalised)
                    -- print(screenSpaceVertices[index])

                end

                if vertexIndex == 2 then

                    for index, vertex in ipairs(screenSpaceVertices) do

                        table.insert(faceScreenSpaceVertices, vertex)
                        
                    end

                else
                        
                    table.insert(faceScreenSpaceVertices, screenSpaceVertices[#screenSpaceVertices])

                end

                for index, vertex in pairs(screenSpaceVertices) do

                    if index == #screenSpaceVertices then
                        
                        goto continue

                    end

                    local tri = Triangle2D.new(screenSpaceVertices[1], vertex, screenSpaceVertices[index + 1])

                    local denominator = tri.VectorBC.Y * tri.VectorCA.X + tri.VectorBC.X * tri.VectorCA.Y

                    local topLeft, bottomRight = tri:GetBoundingBox()
                    local edgeFunctions = {tri:GetEdgeFunctions()}
                    local edgeFunctionVectors = {tri.VectorAB, tri.VectorBC, tri.VectorCA}
                    local startEdgeFunctionValues = {}
                    local edgeFunctionValues = {}
                    local column = 1

                    for x = topLeft.X, bottomRight.X do

                        for y = topLeft.Y, bottomRight.Y do

                            --Calculate edge function values for first pixel
                            if x == topLeft.X and y == topLeft.Y then
                                
                                for index, edgeFunction in ipairs(edgeFunctions) do
                                
                                    edgeFunctionValues[index] = edgeFunction(x, y)
                                    startEdgeFunctionValues[index] = edgeFunctionValues[index]

                                end

                            end

                            -- local isInTriangle, isEdge = tri:IsInTriangle(x, y)
                            -- isEdge = false
                            local isInTriangle = edgeFunctionValues[1] >= 0 and edgeFunctionValues[2] >= 0 and edgeFunctionValues[3] >= 0
                            or edgeFunctionValues[1] <= 0 and edgeFunctionValues[2] <= 0 and edgeFunctionValues[3] <= 0
                            if isInTriangle then

                                local vertexAWeight = (-tri.VectorBC.Y * (x - tri.Vertex3.X) + tri.VectorBC.X * (y - tri.Vertex3.Y)) / denominator
                                local vertexBWeight = (tri.VectorCA.Y * (x - tri.Vertex3.X) + tri.VectorCA.X * (y - tri.Vertex3.Y)) / denominator
                                local vertexCWeight = 1 - vertexAWeight - vertexBWeight
                                local z = vertexAWeight * tri.Vertex1.Z + vertexBWeight * tri.Vertex2.Z + vertexCWeight * tri.Vertex3.Z
                                
                                local depthBufferIndex = math.floor(y) * imageSizeX + math.floor(x)
                                -- print(y, x)
                                if z <= depthBuffer[depthBufferIndex] then

                                    depthBuffer[depthBufferIndex] = z
                                    local clampedX = math.min(math.max(x - 1, 0), imageSizeX - 1)
                                    local clampedY = math.min(math.max(y - 1, 0), imageSizeY - 1)
                                    -- imageData:setPixel(clampedX, clampedY, not(isEdge) and 1 or 0, not(isEdge) and 0 or 1, 0, 1)
                                    imageData:setPixel(clampedX, clampedY, cubeIndex == 1 and 1 or 0, 0, cubeIndex == 1 and 0 or 1, 1)

                                end

                            end

                            for index = 1, 3 do
                            
                                edgeFunctionValues[index] = edgeFunctionValues[index] + edgeFunctionVectors[index].X
                                
                            end

                        end

                        for index = 1, 3 do
                        
                            edgeFunctionValues[index] = startEdgeFunctionValues[index] - column * edgeFunctionVectors[index].Y

                        end

                        column = column + 1

                    end

                    ::continue::

                end

            end

        end
    
    end

end

function love.update()

    viewCam.Transform = rotate * viewCam.Transform
    -- viewCam.Transform.Elements[12] = viewCam.Transform.Elements[12] - 0.01

end

function love.draw()

    local start = love.timer.getTime()

    renderFrame()

    for x = 0, imageSizeX - 1 do
    
        imageData:setPixel(x, imageSizeY - 1, 0, 1, 0, 1)

    end

    local now = love.timer.getTime()

    local width, height = love.graphics.getDimensions()
    image:replacePixels(imageData)
    love.graphics.draw(image, 0, 0, 0, 1, 1)--width / imageSizeX, height / imageSizeY)

end
