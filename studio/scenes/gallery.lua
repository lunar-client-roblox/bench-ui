-- studio/scenes/gallery.lua — mesh pipeline demo (run: render --script this file)
-- Proves the scriptable API: procedural meshes, materials, animation hooks.
local V3, CFrame, Color3 = Vector3, CFrame, Color3
local mesh = Studio.mesh
local add = Studio.addMesh

-- pedestal
add(mesh.box(), {
    size = V3.new(6, 0.5, 6), cframe = CFrame.new(0, 0.25, 0),
    color = Color3.fromRGB(38, 42, 58), material = Enum.Material.Slate,
    name = "Pedestal",
})

-- a torus that spins each frame (driven by RenderStepped)
local ring = add(mesh.torus(40, 14, 0.16), {
    size = V3.new(4, 4, 4), cframe = CFrame.new(0, 3.4, 0),
    color = Color3.fromRGB(255, 96, 214), material = Enum.Material.Neon,
    name = "SpinRing", doubleSided = true,
})

-- glass orb floating in front of the ring
add(mesh.sphere(24, 36), {
    size = V3.new(1.5, 1.5, 1.5), cframe = CFrame.new(0, 3.4, 1.9),
    color = Color3.fromRGB(160, 220, 255), material = Enum.Material.Glass,
    transparency = 0.5, name = "Orb",
})

-- capsule pillar (uniform cross-section so the caps stay round)
add(mesh.capsule(12, 24), {
    size = V3.new(1.1, 4.6, 1.1), cframe = CFrame.new(-4.4, 2.8, 0),
    color = Color3.fromRGB(120, 255, 190), material = Enum.Material.Neon,
    name = "Pillar", transparency = 0.3, doubleSided = true,
})

-- cone crown
add(mesh.cone(24), {
    size = V3.new(1.6, 1.6, 1.6), cframe = CFrame.new(4.4, 5.2, 0),
    color = Color3.fromRGB(255, 214, 120), material = Enum.Material.Neon,
    name = "Cone",
})

-- sword prop, tilted
add(mesh.sword(), {
    size = V3.new(1.1, 1.1, 1.1),
    cframe = CFrame.new(3.6, 2.0, 1.4) * CFrame.Angles(0, math.rad(-30), math.rad(18)),
    color = Color3.fromRGB(214, 226, 244), material = Enum.Material.Metal,
    name = "Sword",
})

local t = 0
RunService.RenderStepped:Connect(function(dt)
    t = t + dt
    local cf = CFrame.new(0, 3.4, 0) * CFrame.Angles(math.rad(70), t * 1.1, math.rad(12))
    ring.CFrame = cf
end)

print("gallery scene ready: " .. tostring(#Studio.world:collectParts()) .. " parts")
