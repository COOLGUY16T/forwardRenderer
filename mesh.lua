local Matrix4 = require("matrix4")

local Mesh = {}
Mesh.__index = Mesh

--Creates a new mesh at the origin
--OriginVertices: A list of the vertices of the mesh relative to the origin of the mesh
--Faces: A list of tables that each represent a face and contain the indices of the vertices of that face
function Mesh.new(OriginVertices, Faces)

    local newMesh = {}
    newMesh.OriginVertices = OriginVertices
    newMesh.Faces = Faces
    newMesh.Transform = Matrix4.identity()

    setmetatable(newMesh, Mesh)
    return newMesh

end

--Returns the Mesh's OriginVertices transformed by the Mesh's Transform
function Mesh:GetTransformedVertices()

    local transformedVertices = {}

    for index, vertex in pairs(self.OriginVertices) do
    
        transformedVertices[index] = self.Transform * vertex

    end

    return transformedVertices

end

return Mesh