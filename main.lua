local love = love

local Camera = require("camera")
local DistanceLight = require("distanceLight")
local Matrix4 = require("matrix4")
local Mesh = require("mesh")
local Triangle2D = require("triangle2d")
local Vector3 = require("vector3")
local Vector4 = require("vector4")

local imageSizeX = 240
local imageSizeY = 240
local imageData = love.image.newImageData(imageSizeX, imageSizeY)
local image = love.graphics.newImage(imageData)

local viewCam = Camera.new(70, 0.05, 50)
viewCam.Transform = Matrix4.Translation(0, 0, 20) * viewCam.Transform

local light = DistanceLight.new(Vector3.new(0, 0, -1), 1)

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

local rotate = Matrix4.Rotation(0, math.rad(1), 0)

function love.load()

    viewCam.Transform = Matrix4.Rotation(9, math.rad(40), 0) * viewCam.Transform

    local newCube1 = Mesh.new(
        {
            Vector4.new(-1,  2, -3),
            Vector4.new( 1,  2, -3),
            Vector4.new( 1, 0, -3),
            Vector4.new(-1, 0, -3),

            Vector4.new(-1,  2, -1),
            Vector4.new( 1,  2, -1),
            Vector4.new( 1, 0, -1),
            Vector4.new(-1, 0, -1)
        },
        {
            1, 2, 3, --Front 1
            3, 4, 1, --Font 2
            7, 6, 5, --Back 1
            5, 8, 7, --Back 2
            6, 2, 1, --Top 1
            1, 5, 6, --Top 2
            8, 4, 3, --Bottom 1
            3, 7, 8, --Bottom 2
            8, 5, 1, --Left 1
            1, 4, 8, --Left 2
            2, 6, 7, --Right 1
            7, 3, 2 --Right 2
        },
        {
            Vector3.new(0, 0, -1),
            Vector3.new(0, 0, 1),
            Vector3.new(0, 1, 0),
            Vector3.new(0, -1, 0),
            Vector3.new(-1, 0, 0),
            Vector3.new(1, 0, 0),
        },
        {1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6}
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
            7, 6, 5, --Back 1
            5, 8, 7, --Back 2
            6, 2, 1, --Top 1
            1, 5, 6, --Top 2
            8, 4, 3, --Bottom 1
            3, 7, 8, --Bottom 2
            8, 5, 1, --Left 1
            1, 4, 8, --Left 2
            2, 6, 7, --Right 1
            7, 3, 2 --Right 2
        },
        {
            Vector3.new(0, 0, -1),
            Vector3.new(0, 0, 1),
            Vector3.new(0, 1, 0),
            Vector3.new(0, -1, 0),
            Vector3.new(-1, 0, 0),
            Vector3.new(1, 0, 0),
        },
        {1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6}
    )

    table.insert(cubes, newCube1)
    table.insert(cubes, newCube2)

end

local function renderCube()

    assert()

end

local function drawTriangle(ImageData, Triangle, R, G, B)

    assert(type(ImageData) == "userdata" and ImageData:typeOf("ImageData"), "ImageData must be an ImageData.")
    assert(getmetatable(Triangle) == Triangle2D, "Triangle must be a Triangle2D.")
    for _, part in pairs({R, G, B}) do
    
        assert(type(part) == "number", "R, G, and B must be numbers.")

    end
    
    local denominator = Triangle.VectorBC.X * Triangle.VectorCA.Y - Triangle.VectorBC.Y * Triangle.VectorCA.X

    local topLeft, bottomRight = Triangle:GetBoundingBox()
    local edgeFunctions = {Triangle:GetEdgeFunctions()}
    local edgeFunctionVectors = {Triangle.VectorAB, Triangle.VectorBC, Triangle.VectorCA}
    local startEdgeFunctionValues = {}
    local edgeFunctionValues = {}
    local column = 1

    --Test each fragment in triangle's bounding box to see if it is in the triangle
    for x = topLeft.X, bottomRight.X do

        for y = topLeft.Y, bottomRight.Y do

            --Calculate edge function values for first fragment
            if x == topLeft.X and y == topLeft.Y then
                
                for index, edgeFunction in ipairs(edgeFunctions) do
                
                    edgeFunctionValues[index] = edgeFunction(math.floor(x), math.floor(y))
                    startEdgeFunctionValues[index] = edgeFunctionValues[index]

                end

            end

            --Calculate if fragment is in triangle
            local isInTriangle = edgeFunctionValues[1] >= 0 and edgeFunctionValues[2] >= 0 and edgeFunctionValues[3] >= 0
            or edgeFunctionValues[1] <= 0 and edgeFunctionValues[2] <= 0 and edgeFunctionValues[3] <= 0
            if isInTriangle then

                --Calculate the fragment's depth by interpolating depth of each vertex of triangle
                local vertexAWeight = (-Triangle.VectorBC.Y * (x - Triangle.Vertex3.X) + Triangle.VectorBC.X * (y - Triangle.Vertex3.Y)) / denominator
                local vertexBWeight = (-Triangle.VectorCA.Y * (x - Triangle.Vertex3.X) + Triangle.VectorCA.X * (y - Triangle.Vertex3.Y)) / denominator
                local vertexCWeight = 1 - vertexAWeight - vertexBWeight
                local z = vertexAWeight * Triangle.Vertex1.Z + vertexBWeight * Triangle.Vertex2.Z + vertexCWeight * Triangle.Vertex3.Z
                
                local depthBufferIndex = math.floor(y) * imageSizeX + math.floor(x) + 1
                
                --Replace the fragment at this position if this fragment is closer to the camera
                if z <= depthBuffer[depthBufferIndex] then
                    
                    depthBuffer[depthBufferIndex] = z
                    
                    local clampedX = math.min(math.max(x - 1, 0), imageSizeX - 1)
                    local clampedY = math.min(math.max(y - 1, 0), imageSizeY - 1)

                    local r = (meshIndex == 1 and 1 or 0) * brightness
                    local g = 0
                    local b = (meshIndex == 1 and 0 or 1) * brightness
                    
                    --Make faces that are completely black easy to spot
                    -- if brightness == 0 then
                        
                    --     r = 0
                    --     g = 1
                    --     b = 0

                    -- end

                    imageData:setPixel(clampedX, clampedY, r, g, b, 1)

                end

            end

            --Increment edge function value so it is now the value of the edge function applied to the next fragment in the column
            for index = 1, 3 do
            
                edgeFunctionValues[index] = edgeFunctionValues[index] + math.floor(edgeFunctionVectors[index].X)
                
            end

        end

        --Increment edge function value so it is now the value of the edge function applied to the next fragment
        for index = 1, 3 do
        
            edgeFunctionValues[index] = startEdgeFunctionValues[index] - column * math.floor(edgeFunctionVectors[index].Y)

        end

        column = column + 1

    end

    ::continue::

end

local function renderFrame()

    imageData = love.image.newImageData(imageSizeX, imageSizeY)

    local cameraInverseTransform = viewCam.Transform:InverseTransform()
    local projectionMatrix = viewCam:ProjectionMatrix()

    --Initialise the depth buffer
    local depthBuffer = {}
    for i = 1, imageSizeX * imageSizeY do

        depthBuffer[i] = math.huge

    end

    for meshIndex, mesh in ipairs(cubes) do

        local transformedVertices = mesh:GetTransformedVertices()

        --Loop through each face of the mesh
        for faceIndex, vertexIndex1, vertexIndex2, vertexIndex3 in mesh:ThroughFaces() do

            local triVertices = {
                transformedVertices[vertexIndex1],
                transformedVertices[vertexIndex2],
                transformedVertices[vertexIndex3],
            }

            local normal = mesh:GetNormal(faceIndex)
            local brightness = light:GetBrightness(normal, 1)

            --Convert each world space vertex to camera space, then to clip space
            local clipSpaceVertices = {}
            
            for index, vertex in pairs(triVertices) do
            
                clipSpaceVertices[index] = projectionMatrix * (cameraInverseTransform * vertex)

            end

            --Cut off the parts of the triangle that are outside the clipping cube
            local clippedPolygon = clipPolygonAgainstAllPlanes(clipSpaceVertices)
            local screenSpaceVertices = {}

            --Perform the perspective divide to convert to screen space
            for index, vertex in pairs(clippedPolygon) do
            
                local normalised = vertex:WDivide()
                screenSpaceVertices[index] = viewportTransform(normalised)

            end

            for index, vertex in pairs(screenSpaceVertices) do

                if index == #screenSpaceVertices then
                    
                    goto continue

                end

                local tri = Triangle2D.new(screenSpaceVertices[1], vertex, screenSpaceVertices[index + 1])

                local denominator = tri.VectorBC.X * tri.VectorCA.Y - tri.VectorBC.Y * tri.VectorCA.X

                local topLeft, bottomRight = tri:GetBoundingBox()
                local edgeFunctions = {tri:GetEdgeFunctions()}
                local edgeFunctionVectors = {tri.VectorAB, tri.VectorBC, tri.VectorCA}
                local startEdgeFunctionValues = {}
                local edgeFunctionValues = {}
                local column = 1

                --Test each fragment in triangle's bounding box to see if it is in the triangle
                for x = topLeft.X, bottomRight.X do

                    for y = topLeft.Y, bottomRight.Y do

                        --Calculate edge function values for first fragment
                        if x == topLeft.X and y == topLeft.Y then
                            
                            for index, edgeFunction in ipairs(edgeFunctions) do
                            
                                edgeFunctionValues[index] = edgeFunction(math.floor(x), math.floor(y))
                                startEdgeFunctionValues[index] = edgeFunctionValues[index]

                            end

                        end

                        --Calculate if fragment is in triangle
                        local isInTriangle = edgeFunctionValues[1] >= 0 and edgeFunctionValues[2] >= 0 and edgeFunctionValues[3] >= 0
                        or edgeFunctionValues[1] <= 0 and edgeFunctionValues[2] <= 0 and edgeFunctionValues[3] <= 0
                        if isInTriangle then

                            --Calculate the fragment's depth by interpolating depth of each vertex of triangle
                            local vertexAWeight = (-tri.VectorBC.Y * (x - tri.Vertex3.X) + tri.VectorBC.X * (y - tri.Vertex3.Y)) / denominator
                            local vertexBWeight = (-tri.VectorCA.Y * (x - tri.Vertex3.X) + tri.VectorCA.X * (y - tri.Vertex3.Y)) / denominator
                            local vertexCWeight = 1 - vertexAWeight - vertexBWeight
                            local z = vertexAWeight * tri.Vertex1.Z + vertexBWeight * tri.Vertex2.Z + vertexCWeight * tri.Vertex3.Z
                            
                            local depthBufferIndex = math.floor(y) * imageSizeX + math.floor(x) + 1
                           
                            --Replace the fragment at this position if this fragment is closer to the camera
                            if z <= depthBuffer[depthBufferIndex] then
                                
                                depthBuffer[depthBufferIndex] = z
                                
                                local clampedX = math.min(math.max(x - 1, 0), imageSizeX - 1)
                                local clampedY = math.min(math.max(y - 1, 0), imageSizeY - 1)

                                local r = (meshIndex == 1 and 1 or 0) * brightness
                                local g = 0
                                local b = (meshIndex == 1 and 0 or 1) * brightness
                                
                                --Make faces that are completely black easy to spot
                                -- if brightness == 0 then
                                    
                                --     r = 0
                                --     g = 1
                                --     b = 0

                                -- end

                                imageData:setPixel(clampedX, clampedY, r, g, b, 1)

                            end

                        end

                        --Increment edge function value so it is now the value of the edge function applied to the next fragment in the column
                        for index = 1, 3 do
                        
                            edgeFunctionValues[index] = edgeFunctionValues[index] + math.floor(edgeFunctionVectors[index].X)
                            
                        end

                    end

                    --Increment edge function value so it is now the value of the edge function applied to the next fragment
                    for index = 1, 3 do
                    
                        edgeFunctionValues[index] = startEdgeFunctionValues[index] - column * math.floor(edgeFunctionVectors[index].Y)

                    end

                    column = column + 1

                end

                ::continue::

            end

            ::continue2::

        end

    end
    
end

local x = 0

function love.update()

    -- viewCam.Transform = rotate * viewCam.Transform
    light:SetDirection(Vector3.new(math.cos(math.rad(math.floor(x))), 0, math.sin(math.rad(math.floor(x)))))
    x = x + 1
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
    love.graphics.setColor(0.05, 0.05, 0.05, 1)
    love.graphics.rectangle("fill", 0, 0, imageSizeX,imageSizeY)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(image, 0, 0, 0, 1, 1)--width / imageSizeX, height / imageSizeY)

end
