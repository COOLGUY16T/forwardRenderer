---A class that represents 3D objects

---@class Mesh
---@field private _Vertices Vector4[]
---@field private _FaceVertexIndices number[]
---@field private _Normals Vector3[]
---@field private _FaceNormalIndices number[]
---@field private _Albedo number
---@field Name string?
---@field Visible boolean
---@field GetTransformedVertices fun(self: Mesh, Transform: Matrix4): Vector4[]
---@field GetNormals fun(self: Mesh, N: number): Vector3
---@field ThroughFaces fun(self: Mesh): fun(): number, number, number, number
---@field GetAlbedo fun(self: Mesh): number
---@field SetAlbedo fun(self: Mesh, Albedo: number)

local Matrix4 = require("matrix4")
local Vector3 = require("vector3")
local Vector4 = require("vector4")

local Mesh = {}
Mesh.__index = Mesh

---Creates a new mesh at the origin
---@param Vertices Vector4[] A table of the Vector4 vertices of the mesh relative to the origin of the mesh
---@param FaceVertexIndices number[] A table where every group of 3 consecutive vertices represents the vertices of one face of the mesh
---@param FaceNormals Vector3[] A table of Vector3s where each Vector4 represents the normal of the corresponding face in FaceVertexIndices
---@param FaceNormalIndices number[] A table of numbers where each number denotes the index of the normal in the FaceNormals table that the corresponding face in FaceVertexIndices has
---@param Name string? An optional identifier for the mesh
---@return Mesh
function Mesh.new(Vertices, FaceVertexIndices, FaceNormals, FaceNormalIndices, Name)
    
    for _, vertex in pairs(Vertices) do
    
        assert(getmetatable(vertex) == Vector4, "All elements of Vertices must be Vector4s, got " ..  type(vertex))

    end

    for _, normal in pairs(FaceNormals) do
    
        assert(getmetatable(normal) == Vector3, "All elements of FaceNormals must be Vector3s, got " ..  type(normal))

    end

    local newMesh = {}
    newMesh._Vertices = Vertices
    newMesh._FaceVertexIndices = FaceVertexIndices
    newMesh._Normals = FaceNormals
    newMesh._FaceNormalIndices = FaceNormalIndices
    newMesh.Name = Name
    newMesh.Visible = true
    newMesh._Albedo = 0.18

    setmetatable(newMesh, Mesh)
    return newMesh

end

--Returns the Mesh's Vertices transformed by the given Transform Matrix4, or untransformed if no Transform is given
function Mesh:GetTransformedVertices(Transform)

    assert(getmetatable(Transform) == Matrix4 or not(Transform), "Transform must be a Matrix4 or nil")

    local transformedVertices = {}

    for index, vertex in pairs(self._Vertices) do
    
        transformedVertices[index] = Transform and Transform * vertex or vertex

    end

    return transformedVertices

end

--Returns the normal of the Mesh's Nth face 
function Mesh:GetNormal(N)

    assert(type(N) == "number", "N must be a number.")

    return self._Normals[self._FaceNormalIndices[N]]

end

--Returns an iterator that loops through every face of the Mesh, returning the indices of the next face of the Mesh each time it is called
function Mesh:ThroughFaces()

    local faceIndex = 0
    local faceCount = math.floor(#self._FaceVertexIndices / 3)

    return function()

        faceIndex = faceIndex + 1
        if faceIndex > faceCount then
            
            return

        end

        return faceIndex, self._FaceVertexIndices[faceIndex * 3 - 2], self._FaceVertexIndices[faceIndex * 3 - 1], self._FaceVertexIndices[faceIndex * 3]

    end

end

function Mesh:GetAlbedo()

    return self._Albedo

end

function Mesh:SetAlbedo(Albedo)

    assert(type(Albedo) == "number", "Albedo must be a number.")
    Albedo = math.min(1, math.max(0, Albedo))
    self._Albedo = Albedo

end

return Mesh