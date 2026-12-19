local Matrix4 = require("matrix4")
local Vector3 = require("vector3")
local Vector4 = require("vector4")

local Mesh = {}
Mesh.__index = Mesh

--Creates a new mesh at the origin
--Vertices: A table of the Vector4 vertices of the mesh relative to the origin of the mesh
--FaceVertexIndices: A table where every group of 3 consecutive vertices represents the vertices of one face of the mesh
--FaceNormals: A table of Vector3s where each Vector4 represents the normal of the corresponding face in FaceVertexIndices
--FaceNormalIndices: A table of numbers where each number denotes the index of the normal in the FaceNormals table that the corresponding face in FaceVertexIndices has
--Name: An optional name for the mesh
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