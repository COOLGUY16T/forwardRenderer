local Matrix4 = require("matrix4")

local Mesh = {}
Mesh.__index = Mesh

--Creates a new mesh at the origin
--Vertices: A table of the Vector4 vertices of the mesh relative to the origin of the mesh
--FaceVertexIndices: A table where every group of 3 consecutive vertices represents the vertices of one face of the mesh
--FaceNormals: A table of Vector4s where each Vector4 represents the normal of the corresponding face in FaceVertexIndices
function Mesh.new(Vertices, FaceVertexIndices, FaceNormals)

    local newMesh = {}
    newMesh._Vertices = Vertices
    newMesh._FaceVertexIndices = FaceVertexIndices
    newMesh._FaceNormals = FaceNormals
    newMesh.Visible = true
    newMesh.Albedo = 0.18

    setmetatable(newMesh, Mesh)
    return newMesh

end

--Returns the Mesh's Vertices transformed by the given Transform Matrix4, or untransformed if no Transform is given
function Mesh:GetTransformedVertices(Transform)

    local transformedVertices = {}

    for index, vertex in pairs(self._Vertices) do
    
        transformedVertices[index] = Transform and Transform * vertex or vertex

    end

    return transformedVertices

end

--Returns the Mesh's FaceNormals transformed by the Transform Matrix4
function Mesh:GetTransformedNormals(Transform)

    local transformedNormals = {}

    for index, normal in pairs(self._FaceNormals) do
    
        transformedNormals[index] = Transform * normal

    end

    return transformedNormals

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

        return self._FaceVertexIndices[faceIndex * 3 - 2], self._FaceVertexIndices[faceIndex * 3 - 1], self._FaceVertexIndices[faceIndex * 3]

    end

end

return Mesh