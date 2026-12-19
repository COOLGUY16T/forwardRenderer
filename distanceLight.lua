--A class that represents a distance delta light

local Vector3 = require("vector3")

local DistanceLight = {}
DistanceLight.__index = DistanceLight

--Creates a new DistanceLight with the given Direction and Intensity
--Direction: The 3D direction of the DistanceLight
--Intensity: The brightness of the DistanceLight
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
function DistanceLight:GetBrightness(Normal, Albedo)

    --Change to assert!!!!
    if getmetatable(Normal) ~= Vector3 then
        
        error("Normal must be a Vector3, got " .. type(Normal))

    end

    if type(Albedo) ~= "number" then
        
        error("Albedo must be a Vector3")

    end
    
    Normal = Normal:Unit()
    return Albedo / math.pi * self._Intensity * math.max(Normal:Dot(self._Direction), 0)

end

return DistanceLight