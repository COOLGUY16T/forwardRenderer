--A class that represents a triangle in 2 dimensions

---@class Triangle2D
---@field Vertex1 Vector2 | Vector3
---@field Vertex2 Vector2 | Vector3
---@field Vertex3 Vector2 | Vector3
---@field VectorAB Vector2 | Vector3
---@field VectorBC Vector2 | Vector3
---@field VectorCA Vector2 | Vector3
---@field IsInTriangle fun(self: Triangle2D, X: number, Y: number): boolean
---@field GetEdgeFunctions fun(self: Triangle2D): (fun(X: number, Y: number): number), (fun(X: number, Y: number): number), (fun(X: number, Y: number): number)
---@field GetBoundingBox fun(self: Triangle2D): Vector4, Vector4

local Vector4 = require("vector4")
local Vector3 = require("vector3")
local Vector2 = require("vector2")

local Triangle2D = {}
Triangle2D.__index = Triangle2D

---@return Triangle2D
function Triangle2D.new(Vertex1, Vertex2, Vertex3)

    for i, vertex in pairs({Vertex1, Vertex2, Vertex3}) do
    
        assert(
            getmetatable(vertex) == Vector2 or getmetatable(vertex) == Vector3 or getmetatable(vertex) == Vector4,
            "Vertex" .. i .. " must be a Vector2, Vector3, or Vector4, got " .. type(vertex)
        )

    end

    local newTriangle2D = {}
    newTriangle2D.Vertex1 = Vertex1
    newTriangle2D.Vertex2 = Vertex2
    newTriangle2D.Vertex3 = Vertex3

    newTriangle2D.VectorAB = newTriangle2D.Vertex2 - newTriangle2D.Vertex1
    newTriangle2D.VectorBC = newTriangle2D.Vertex3 - newTriangle2D.Vertex2
    newTriangle2D.VectorCA = newTriangle2D.Vertex1 - newTriangle2D.Vertex3

    setmetatable(newTriangle2D, Triangle2D)
    return newTriangle2D

end

--Returns whether the given point lies inside the triangle and whether the point lies on an edge of the triangle
function Triangle2D:IsInTriangle(X, Y)

    assert(type(X) == "number" and type(Y) == "number", "X and Y must be numbers")

    -- local vectorAB = self.VectorAB
    -- local vectorAC = self.VectorAC
    -- local vectorAPx = X - self.Vertex1.X
    -- local vectorAPy = Y - self.Vertex1.Y
    -- local coefficient1 = (vectorAPx * vectorAB.Y - vectorAPy * vectorAB.X) / (vectorAC.X * vectorAB.Y - vectorAC.Y * vectorAB.X)
    -- local coefficient2 = (vectorAPx * vectorAC.Y - vectorAPy * vectorAC.X) / (vectorAB.X * vectorAC.Y - vectorAB.Y * vectorAC.X)
    -- return coefficient1 > 0 and coefficient2 > 0 and coefficient1 + coefficient2 < 1, coefficient1 <= 0.01 or coefficient2 <= 0.01 or coefficient1 + coefficient2 >= 0.99

    local edgeFunctions = {self:GetEdgeFunctions()}
    local values = {
        edgeFunctions[1](X, Y),
        edgeFunctions[2](X, Y),
        edgeFunctions[3](X, Y)
    }

    return values[1] >= 0 and values[2] >= 0 and values[3] >= 0
        or values[1] <= 0 and values[2] <= 0 and values[3] <= 0,
        values[1] == 0 or values[2] == 0 or values[3] == 0
    

end

function Triangle2D:GetEdgeFunctions()

    return function(X, Y)

        return self.VectorAB.X * (Y - self.Vertex1.Y) - self.VectorAB.Y * (X - self.Vertex1.X)

    end,

    function(X, Y)

        return self.VectorBC.X * (Y - self.Vertex2.Y) - self.VectorBC.Y * (X - self.Vertex2.X)

    end,

    function(X, Y)

        return self.VectorCA.X * (Y - self.Vertex3.Y) - self.VectorCA.Y * (X - self.Vertex3.X)

    end

end

--Returns the top-left and bottom-right positions of the smallest axis-aligned rectangle that encloses the triangle
function Triangle2D:GetBoundingBox()

    local minX = math.min(self.Vertex1.X, self.Vertex2.X, self.Vertex3.X)
    local minY = math.min(self.Vertex1.Y, self.Vertex2.Y, self.Vertex3.Y)
    local maxX = math.max(self.Vertex1.X, self.Vertex2.X, self.Vertex3.X)
    local maxY = math.max(self.Vertex1.Y, self.Vertex2.Y, self.Vertex3.Y)
    return Vector4.new(minX, minY), Vector4.new(maxX, maxY)

end

return Triangle2D