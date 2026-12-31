-- Class that represents 2-vectors over R

---@class Vector2
---@field X number
---@field Y number
---@field GetElements fun(self: Vector2): number[]
---@field Dot fun(self: Vector2, OtherVector): number
---@field Lerp fun(self: Vector2, OtherVector: Vector2, Alpha: number): Vector2
---@field Unit fun(self: Vector2): Vector2
---@field Cross fun(self: Vector2, OtherVector): number

local Vector2 = {}
Vector2.__index = Vector2

Vector2.__tostring = function(Vector)

    return string.format("(%s, %s)", Vector.X, Vector.Y)

end

Vector2.__add = function(VectorA, VectorB)

    return Vector2.new(
        VectorA.X + VectorB.X,
        VectorA.Y + VectorB.Y
    )

end

Vector2.__unm = function(VectorA)

    return Vector2.new(
        -VectorA.X,
        -VectorA.Y
    )

end

Vector2.__sub = function(VectorA, VectorB)

    return VectorA + -VectorB

end

Vector2.__mul = function(OperandA, OperandB)

    local scalar = type(OperandA) == "number" and OperandA or (type(OperandB) == "number" and OperandB or nil)
    local vector = OperandA == scalar and OperandB or OperandA

    if not(scalar) then

        error("A vector can only be multiplied by a number")

    end

    return Vector2.new(
        vector.X * scalar,
        vector.Y * scalar
    )

end

Vector2.__eq = function(VectorA, VectorB)

    return getmetatable(VectorA) == getmetatable(VectorB) and VectorA.X == VectorB.X and VectorA.Y == VectorB.Y

end

--- Creates a new Vector2 with the given components
---@param X number
---@param Y number
---@return Vector2
function Vector2.new(X, Y)

    local newVector2 = {}
    newVector2.X = X or 0
    newVector2.Y = Y or 0

    setmetatable(newVector2, Vector2)
    return newVector2

end

--Returns a table containing the components of the Vector2
function Vector2:GetElements()

    return {Vector2.X, Vector2.Y}

end

--Returns the dot product of the Vector2 and OtherVector
function Vector2:Dot(OtherVector)

    return Vector2.X * OtherVector.X + Vector2.Y * OtherVector.Y

end

--Interpolates between the two Vector2s, returning a Vector2 a fraction of the way between the Vector2 and OtherVector, given by Alpha
function Vector2:Lerp(OtherVector, Alpha)

    return Vector2 * (1 - Alpha) + Alpha * OtherVector

end

--Returns a unit vector in the same direction as the Vector2
function Vector2:Unit()

    local magnitude = math.sqrt(Vector2.X ^ 2 + Vector2.Y ^ 2)
    
    if magnitude == 1 then
        
        return Vector2.new(Vector2.X, Vector2.Y)

    end
    
    return Vector2 * (1 / magnitude)

end

--Returns the cross product of the Vector2 and OtherVector
function Vector2:Cross(OtherVector)

    return self.X * OtherVector.Y - self.Y * OtherVector.X

end

return Vector2
