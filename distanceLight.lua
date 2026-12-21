--A class that represents a delta distance light

---@class DistanceLight
---@field private _Direction Vector3
---@field private _Intensity number
---@field GetIntensity fun(self: DistanceLight): number
---@field SetIntensity fun(self: DistanceLight, Intensity: number)
---@field GetDirection fun(self: DistanceLight): Vector3
---@field SetDirection fun(self: DistanceLight, Direction: Vector3)
---@field CalculateBrightness fun(self:DistanceLight, Normal: Vector3, Albedo: number): number

local Vector3 = require("vector3")

local DistanceLight = {}
DistanceLight.__index = DistanceLight

--Creates a new DistanceLight with the given Direction and Intensity
---@param Direction Vector3 The 3D direction of the DistanceLight
---@param Intensity number The brightness of the DistanceLight, ranges from 0 to 1 inclusive
---@return DistanceLight
function DistanceLight.new(Direction, Intensity)

    local newDistanceLight = {}
    newDistanceLight._Direction = Direction
    newDistanceLight._Intensity = Intensity

    setmetatable(newDistanceLight, DistanceLight)
    return newDistanceLight

end

--Returns the Intensity of the DistanceLight
function DistanceLight:GetIntensity()

    return self._Intensity

end

--Updates the Intensity of the DistanceLight
function DistanceLight:SetIntensity(Intensity)

    if not(tonumber(Intensity)) then
        
        error("Intensity must be a number")

    end

    Intensity = math.min(math.max(Intensity, 0), 1)
    self._Intensity = Intensity

end

--Returns the Direction of the DistanceLight
function DistanceLight:GetDirection()

    return self._Direction

end

--Updates the Direction of the DistanceLight
function DistanceLight:SetDirection(Direction)

    if getmetatable(Direction) ~= Vector3 then
        
        error("Direction must be a Vector3")

    end

    Direction = Direction:Unit()
    self._Direction = Direction

end

--Calculates the brightness value (0-1) of a surface illuminated by the DistanceLight using diffuse shading
function DistanceLight:CalculateBrightness(Normal, Albedo)

    assert(getmetatable(Normal) == Vector3, "Normal must be a Vector3, got " .. type(Normal))
    assert(type(Albedo) == "number", "Albedo must be a number")
    
    Normal = Normal:Unit()
    return Albedo / math.pi * self._Intensity * math.max(Normal:Dot(self._Direction), 0)

end

return DistanceLight