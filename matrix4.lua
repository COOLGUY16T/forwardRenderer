-- Class that represents a 4x4 matrix that supports matrix operations
local Vector4 = require("vector4")

local Matrix4 = {}
Matrix4.__index = Matrix4

local function matrixMultiply(MatrixElements1, Rows1, Columns1, MatrixElements2, Rows2, Columns2)

    if Columns1 ~= Rows2 then

        return

    end

    local newMatrixElements = {}

    for rowIndex = 1, Rows1 do

        for columnIndex = 1, Columns2 do

            local product = 0
            for itemIndex = 1, Columns1 do

                product = product + MatrixElements1[(rowIndex - 1) * Columns1 + itemIndex] *
                              MatrixElements2[columnIndex + Columns2 * (itemIndex - 1)]

            end

            newMatrixElements[(rowIndex - 1) * Columns2 + columnIndex] = product

        end

    end

    return newMatrixElements

end

Matrix4.__mul = function(Operand1, Operand2)

    for _, operand in pairs({Operand1, Operand2}) do

        if getmetatable(operand) ~= Vector4 and getmetatable(operand) ~= Matrix4 then

            error("Operands of multiplication must be Matrix4 or Vector4")

        end

    end

    local operand1Meta = getmetatable(Operand1)
    local operand1Rows = (operand1Meta == Vector4 or operand1Meta == Matrix4) and 4 or nil
    local operand1Columns = operand1Meta == Vector4 and 1 or (operand1Meta == Matrix4 and 4 or nil)

    local operand2Meta = getmetatable(Operand2)
    local operand2Rows = (operand2Meta == Vector4 or operand2Meta == Matrix4) and 4 or nil
    local operand2Columns = operand2Meta == Vector4 and 1 or (operand2Meta == Matrix4 and 4 or nil)

    if operand1Columns ~= operand2Rows then

        error(string.format("Operands are not multiplicatively conformable (%d x %d and %d x %d)", operand1Rows,
            operand1Columns, operand2Rows, operand2Columns))

    end

    local operand1Elements = Operand1.Elements or Operand1:GetElements()
    local operand2Elements = Operand2.Elements or Operand2:GetElements()
    local productElements = matrixMultiply(operand1Elements, operand1Rows, operand1Columns, operand2Elements,
        operand2Rows, operand2Columns)


    local product = operand2Columns == 1 and Vector4.new(unpack(productElements)) or
                        (operand2Columns == 4 and Matrix4.new(unpack(productElements)) or productElements)
    return product

end

Matrix4.__tostring = function(Matrix)

    local output = ""
    for index, element in pairs(Matrix.Elements) do

        output = output .. element .. ", " .. ((index > 1 and index % 4 == 0) and "\n" or "")

    end

    return output

end

--Creates a 4x4 matrix with the given elements (M11, M12, M13, and M14 are the elements of the first row)
function Matrix4.new(M11, M12, M13, M14, M21, M22, M23, M24, M31, M32, M33, M34, M41, M42, M43, M44)

    local newMatrix = {}
    newMatrix.Elements = {M11, M12, M13, M14, M21, M22, M23, M24, M31, M32, M33, M34, M41, M42, M43, M44}

    setmetatable(newMatrix, Matrix4)
    return newMatrix

end

--Returns the 4x4 identity matrix
function Matrix4.identity()

    return Matrix4.new(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)

end

--Returns the inverse transformation of the matrix if the Matrix4 is a transformation matrix (containing up, right, and look vector componenets in the 3x3 matrix in the top left, and a translation component in the last column)
function Matrix4:InverseTransform()

    local elements = self.Elements
    local rx, ry, rz = elements[1], elements[5], elements[9]
    local ux, uy, uz = elements[2], elements[6], elements[10]
    local bx, by, bz = elements[3], elements[7], elements[11]

    local m11, m12, m13 = rx, ry, rz
    local m21, m22, m23 = ux, uy, uz
    local m31, m32, m33 = bx, by, bz

    local position = Vector4.new(elements[4], elements[8], elements[12])
    local m14, m24, m34 = -Vector4.new(rx, ry, rz):Dot(position), -Vector4.new(ux, uy, uz):Dot(position), -Vector4.new(bx, by, bz):Dot(position)
    local m41, m42, m43, m44 = 0, 0, 0, 1

    local inverse = Matrix4.new(m11, m12, m13, m14, m21, m22, m23, m24, m31, m32, m33, m34, m41, m42, m43, m44)
    return inverse

end

--Provides a transformation matrix with the rotational components providing an intrinsic rotation in the order X,Y,Z about the axes through the angles givben in radians
function Matrix4.Rotation(AngleX, AngleY, AngleZ)
        
    local sinX = math.sin(AngleX)
    local cosX = math.cos(AngleX)

    local sinY = math.sin(AngleY)
    local cosY = math.cos(AngleY)

    local sinZ = math.sin(AngleZ)
    local cosZ = math.cos(AngleZ)

    return Matrix4.new(
        cosZ * cosY, cosZ * sinY * sinX - sinZ * cosX, cosZ * sinY * cosX + sinZ * sinX, 0,
        sinZ * cosY, sinZ * sinY * sinX + cosZ * cosX, sinZ * sinY * cosX - cosZ * sinX, 0,
        -sinY, cosY * sinX, cosY * cosX, 0,
        0, 0, 0, 1
    )   

end

--Returns a matrix that represents a translation with the given components
function Matrix4.Translation(X, Y, Z)

    return Matrix4.new(
        1, 0, 0, X,
        0, 1, 0, Y,
        0, 0, 1, Z,
        0, 0, 0, 1
    )

end

return Matrix4
