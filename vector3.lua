-- Class that represents 3 vectors over R
local Vector3 = {}
Vector3.__index = Vector3

Vector3.__tostring = function(Vector)

    return string.format("(%s, %s, %s)", Vector.X, Vector.Y, Vector.Z)

end

Vector3.__add = function(VectorA, VectorB)

    return Vector3.new(
        VectorA.X + VectorB.X,
        VectorA.Y + VectorB.Y,
        VectorA.Z + VectorB.Z
    )

end

Vector3.__unm = function(VectorA)

    return Vector3.new(
        -VectorA.X,
        -VectorA.Y,
        -VectorA.Z
    )

end

Vector3.__sub = function(VectorA, VectorB)

    return VectorA + -VectorB

end

Vector3.__mul = function(OperandA, OperandB)

    local scalar = type(OperandA) == "number" and OperandA or (type(OperandB) == "number" and OperandB or nil)
    local vector = OperandA == scalar and OperandB or OperandA

    if not(scalar) then

        error("A vector can only be multiplied by a number")

    end

    return Vector3.new(
        vector.X * scalar,
        vector.Y * scalar,
        vector.Z * scalar
    )

end

Vector3.__eq = function(VectorA, VectorB)

    return getmetatable(VectorA) == getmetatable(VectorB) and VectorA.X == VectorB.X and VectorA.Y == VectorB.Y and VectorA.Z == VectorB.Z

end

function Vector3.new(X, Y, Z)

    local newVector3 = {}
    newVector3.X = X or 0
    newVector3.Y = Y or 0
    newVector3.Z = Z or 0

    setmetatable(newVector3, Vector3)
    return newVector3

end

--Returns a table containing the components of the Vector3
function Vector3:GetElements()

    return {self.X, self.Y, self.Z}

end

--Returns the dot product of the Vector3 and OtherVector
function Vector3:Dot(OtherVector)

    return self.X * OtherVector.X + self.Y * OtherVector.Y + self.Z * OtherVector.Z

end

--Interpolates between the two Vector3s, returning a Vector3 a fraction of the way between the Vector3 and OtherVector, given by Alpha
function Vector3:Lerp(OtherVector, Alpha)

    return self * (1 - Alpha) + Alpha * OtherVector

end

--Returns the unit vector of the Vector3
function Vector3:Unit()

    local magnitude = math.sqrt(self.X ^ 2 + self.Y ^ 2 + self.Z ^ 2)
    
    if magnitude == 1 then
        
        return Vector3.new(self.X, self.Y, self.Z)

    end
    
    return self * (1 / magnitude)

end

--Returns the cross product of Vector3 and OtherVector
function Vector3:Cross(OtherVector)

    return Vector3.new(
        self.Y * OtherVector.Z - self.Z * OtherVector.Y,
        self.Z * OtherVector.X - self.X * OtherVector.Z,
        self.X * OtherVector.Y - self.Y * OtherVector.X
    )

end

return Vector3
