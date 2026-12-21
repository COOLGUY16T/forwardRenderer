-- Class that represents 4-vectors over R

---@class Vector4
---@field X number
---@field Y number
---@field Z number
---@field W number
---@field GetElements fun(self: Vector4): number[]
---@field Dot fun(self: Vector4, OtherVector: Vector4): number
---@field Lerp fun(self: Vector4, OtherVector: Vector4, Alpha: number): Vector4
---@field WDivide fun(self: Vector4): Vector4

local Vector4 = {}
Vector4.__index = Vector4

Vector4.__tostring = function(Vector)

    return string.format("(%s, %s, %s, %s)", Vector.X, Vector.Y, Vector.Z, Vector.W)

end

Vector4.__add = function(VectorA, VectorB)

    return Vector4.new(
        VectorA.X + VectorB.X,
        VectorA.Y + VectorB.Y,
        VectorA.Z + VectorB.Z,
        VectorA.W + VectorB.W
    )

end

Vector4.__unm = function(VectorA)

    return Vector4.new(
        -VectorA.X,
        -VectorA.Y,
        -VectorA.Z,
        -VectorA.W
    )

end

Vector4.__sub = function(VectorA, VectorB)

    return VectorA + -VectorB

end

Vector4.__mul = function(OperandA, OperandB)

    local scalar = type(OperandA) == "number" and OperandA or (type(OperandB) == "number" and OperandB or nil)
    local vector = OperandA == scalar and OperandB or OperandA

    assert(scalar, "A vector can only be multiplied by a number")

    return Vector4.new(
        vector.X * scalar,
        vector.Y * scalar,
        vector.Z * scalar,
        vector.W * scalar
    )

end

--- Creates a new Vector4 with the given components
---@param X number
---@param Y number
---@param Z number
---@param W number?
---@return Vector4
function Vector4.new(X, Y, Z, W)

    if X and Y and Z then
        
        W = W or 1

    end

    for _, element in pairs({X, Y, Z, W}) do
    
        assert(type(element) == "number", "All components of a Vector4 must be numbers.")

    end

    local newVector4 = {}
    newVector4.X = X or 0
    newVector4.Y = Y or 0
    newVector4.Z = Z or 0
    newVector4.W = W or 0

    setmetatable(newVector4, Vector4)
    return newVector4

end

--Returns the components of the Vector4
function Vector4:GetElements()

    return {self.X, self.Y, self.Z, self.W}

end

--- Returns the dot product of "Vector4" and "OtherVector"
function Vector4:Dot(OtherVector)

    return self.X * OtherVector.X + self.Y * OtherVector.Y + self.Z * OtherVector.Z

end

--Interpolates between the two Vector4s, returning a Vector4 a fraction of the way between the Vector4 and OtherVector, given by Alpha
function Vector4:Lerp(OtherVector, Alpha)

    return self * (1 - Alpha) + Alpha * OtherVector

end

--Returns the Vector4 with every component divided by W
function Vector4:WDivide()

    return Vector4.new(
        self.X / self.W,
        self.Y / self.W,
        self.Z / self.W,
        1
    )

end

return Vector4
