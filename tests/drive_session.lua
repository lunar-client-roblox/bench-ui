-- Drive the events a live session produces but a scripted replay never does:
-- respawn, another player joining/leaving, a jump, and touch/mouse drag on the
-- GUI. Handlers for all of these are connected at load time; an error inside
-- one is swallowed by signal:Fire and the feature silently never happens, so
-- they must be fired explicitly to be tested.
--
-- Returns (frameErrors, clickErrors, eventErrors, inputHandles, clicked).
return function(M, ctx)
    -- The mock installs its globals into M.globals, which is _G on luajit but
    -- a separate table under Luau's read-only sandbox. Modules do not share
    -- the caller's globals, so read them from there rather than `Enum`.
    local G = M.globals or _G
    local Enum = G.Enum
    local Vector3 = G.Vector3

    local rs = ctx.run.RenderStepped
    local gui = ctx.playerGui
    local frameErrors, clickErrors, eventErrors = 0, 0, 0

    local function step(n)
        for _ = 1, n or 1 do
            local ok, err = pcall(function() rs:Fire(1 / 60) end)
            if not ok then
                frameErrors = frameErrors + 1
                if frameErrors <= 5 then print("FRAME ERROR: " .. tostring(err)) end
            end
        end
    end

    local function fire(label, ev, ...)
        if not ev or type(ev.Fire) ~= "function" then return end
        local ok, err = pcall(ev.Fire, ev, ...)
        if not ok then
            eventErrors = eventErrors + 1
            print("EVENT ERROR (" .. label .. "): " .. tostring(err))
        end
        step(1)
    end

    step(60)

    -- Respawn: hookCharacter, walk fx, cosmetic trail rebuild, preview panel.
    local newChar, newHum = ctx.buildCharacter("Tester", 0)
    newChar.Parent = ctx.ws
    ctx.player.Character = newChar
    fire("CharacterAdded", ctx.player.CharacterAdded, newChar)
    step(20)
    fire("Humanoid.Jumping", newHum.Jumping)
    step(10)

    -- Another player joins and leaves: createEsp builds and tears down a cache.
    local joined = M.make("Player", { Name = "Joiner", UserId = 777 }, nil)
    local jchar = ctx.buildCharacter("Joiner", -30)
    jchar.Parent = ctx.ws
    joined.Character = jchar
    fire("PlayerAdded", ctx.players.PlayerAdded, joined)
    step(10)
    fire("PlayerRemoving", ctx.players.PlayerRemoving, joined)
    step(5)

    -- Touch drag on every handle, then the move/release pair. This is the
    -- mobile path (PrimaryTouch), which is how the user actually runs it.
    local touch = {
        UserInputType = Enum.UserInputType.Touch,
        Position = Vector3.new(120, 300, 0),
        Delta = Vector3.new(0, 0, 0),
    }
    local move = {
        UserInputType = Enum.UserInputType.Touch,
        Position = Vector3.new(150, 340, 0),
        Delta = Vector3.new(30, 40, 0),
    }
    local mouseMove = {
        UserInputType = Enum.UserInputType.MouseMovement,
        Position = Vector3.new(160, 360, 0),
        Delta = Vector3.new(10, 20, 0),
    }
    local release = {
        UserInputType = Enum.UserInputType.Touch,
        Position = Vector3.new(160, 360, 0),
        Delta = Vector3.new(0, 0, 0),
    }
    local handles = 0
    for _, inst in ipairs(gui:GetDescendants()) do
        if inst:IsA("GuiObject") and inst.InputBegan
            and type(inst.InputBegan.Fire) == "function" then
            handles = handles + 1
            pcall(inst.InputBegan.Fire, inst.InputBegan, touch)
        end
    end
    fire("UIS.InputChanged", ctx.uis.InputChanged, move)
    fire("UIS.InputChanged", ctx.uis.InputChanged, mouseMove)
    fire("UIS.InputEnded", ctx.uis.InputEnded, release)
    step(10)

    -- Clicks last: one control destroys the GUI, so anything after it would
    -- silently test an empty tree.
    local clicked = 0
    for _, inst in ipairs(gui:GetDescendants()) do
        if inst:IsA("TextButton") then
            clicked = clicked + 1
            local ok, err = pcall(function() inst.Activated:Fire() end)
            if not ok then
                clickErrors = clickErrors + 1
                if clickErrors <= 5 then
                    print("CLICK ERROR on '" .. tostring(inst.Text or "") .. "': " .. tostring(err))
                end
            end
            step(1)
        end
    end

    return frameErrors, clickErrors, eventErrors, handles, clicked
end
