
--====================================
-- WORKSPACE MONSTER SCANNER
-- Digimon: Sovereigns
--====================================

local Workspace = game:GetService("Workspace")

local function ScanMonsters()
    local results = {}
    local total = 0

    for _, obj in ipairs(Workspace:GetDescendants()) do

        if obj:IsA("Model") then
            local humanoid = obj:FindFirstChildOfClass("Humanoid")

            if humanoid and humanoid.Health > 0 then
                local name = obj.Name

                if not results[name] then
                    results[name] = 0
                end

                results[name] += 1
                total += 1
            end
        end
    end

    print("========== MONSTER SCANNER ==========")
    print("Total Models:", total)

    for name, count in pairs(results) do
        print(name, "x" .. count)
    end

    print("Unique Names:", #results)
    print("=====================================")

    return results, total
end

-- Run Scanner
local monsters, total = ScanMonsters()
