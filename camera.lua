--A collection of information that describes a 3D view

local Matrix4 = require("matrix4")

local Camera = {}
Camera.__index = Camera

function Camera.new(FovAngle, NearPlaneDistance, FarPlaneDistance)

    assert(NearPlaneDistance <= FarPlaneDistance, "NearPlaneDistance must be less than FarPlaneDistance.")
    assert(NearPlaneDistance >= 0.005, "NearPlaneDistance must be greater than 0.005.")
    assert(FarPlaneDistance <= 2000, "FarPlaneDistance must be less than 2000.")
    assert(0 < FovAngle and FovAngle < 90, "FovAngle must be between 0 and 90 exclusive.")

    local newCamera = {}
    newCamera.FovAngle = FovAngle --The horizontal complete (not half) angle
    newCamera.NearPlaneDistance = NearPlaneDistance
    newCamera.FarPlaneDistance = FarPlaneDistance
    newCamera.Transform = Matrix4.identity()

    setmetatable(newCamera, Camera)
    return newCamera

end

--Returns a projection matrix that transforms camera-space coordinates into homogenous clip-space coordinates
function Camera:ProjectionMatrix()

    local scale = 1 / math.tan(math.rad(self.FovAngle) / 2)
    local nearToFar = self.FarPlaneDistance - self.NearPlaneDistance
    return Matrix4.new(
        scale, 0, 0, 0,
        0, scale, 0, 0,
        0, 0, -(self.FarPlaneDistance + self.NearPlaneDistance) / nearToFar, -2 * self.NearPlaneDistance * self.FarPlaneDistance / nearToFar,
        0, 0, -1, 0
    )

end

return Camera