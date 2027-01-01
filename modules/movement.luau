local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

local Movement = {
  DefaultSpeed = 200,
  ArriveDistance = 12,
  ActiveTween = nil,
  LastStaticTarget = nil,
  NoClipConn = nil,
  AntiFallForce = nil,
}

local function GetCharParts()
  local char = LocalPlayer.Character
  local hrp = char and char:FindFirstChild("HumanoidRootPart")
  local hum = char and char:FindFirstChild("Humanoid")
  if not (char and hrp and hum and hum.Health > 0) then
      return nil,nil,nil
  end
  return char, hrp, hum
end

-- Bật/Tắt tính năng xuyên tường
function Movement:SetNoClip(enabled)

  -- Tắt xuyên tường
  if not enabled then
    if self.NoClipConn then
       self.NoClipConn:Disconnect()
       self.NoClipConn = nil
    end
    return
  end

  -- Bật xuyên tường
  if self.NoClipConn then return end
  self.NoClipConn = RunService.Stepped:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
      if part:IsA("BasePart") and part.CanCollide then
        part.CanCollide = false
      end
    end
  end)
end

-- Xóa trọng lực kéo rơi và giữ tốc độ
function Movement:SetAntiFall(enabled,hrp)
  -- Tắt trọng lực
  if not enabled then
    if self.AntiFallForce then
      self.AntiFallForce:Destroy()
      self.AntiFallForce = nil
    end
    return
  end

  -- Bật trọng lực
  if not hrp then return end
  if self.AntiFallForce and self.AntiFallForce.Parent == hrp then return end

  self:SetAntiFall(false)
  local bv = Instance.new("BodyVelocity")
  bv.Name = "KaitunAntiFall"
  bv.MaxForce = Vector3.new(1e5,1e5,1e5)
  bv.Velocity = Vector3.zero
  bv.Parent = hrp
  self.AntiFallForce = bv
end

-- Hàm di chuyển chính
local function PlayTweenTo(hrp, targetCF, speed)
  -- Tắt trạng thái di chuyển cũ
  if Movement.ActiveTween then
    Movement.ActiveTween:Cancel()
    Movement.ActiveTween = nil
  end

  -- Lấy khoảng cách và tạo CFrame
  local dist = (hrp.Position - targetCF.Position).Magnitude
  local duration = math.max(dist / (speed or Movement.DefaultSpeed), 0.05)
  local info = TweenInfo.new(duration, Enum.EasingStyle.Linear)

  local tween = TweenService:Create(hrp, info, {CFrame = targetCF})
  Movement.ActiveTween = tween
  tween:Play()
end

function Movement:Stop()
  if self.ActiveTween then
    self.ActiveTween:Cancel()
    self.ActiveTween = nil
  end
  self.LastStaticTarget = nil

  -- Tắt xuyên tường
  if self.NoClipConn then
    self.NoClipConn:Disconnect()
    self.NoClipConn = nil
  end

  -- Tắt trọng lực
  if self.AntiFallForce then
    self.AntiFallForce:Destroy()
    self.AntiFallForce = nil
  end
end

-- === Hàm di chuyển === --
function Movement:MoveToStatic(targetCF, speed, SnapWhenClose)
  local _, hrp = GetCharParts()
  if not hrp then return false end

  local dist = (hrp.Position - targetCF.Position).Magnitude
  if dist <= self.ArriveDistance then
    self:Stop()
    if SnapWhenClose then
      hrp.CFrame = targetCF
    end
    return true
  end

  local changed = (not self.LastStaticTarget) or (self.LastStaticTarget.Position - targetCF.Position).Magnitude > 3

  if not self.ActiveTween or changed then
    self.LastStaticTarget = targetCF
    PlayTweenTo(hrp, targetCF, speed)
    self:SetNoClip(true)
	  self:SetAntiFall(true, hrp)
  end
  return false
end

return Movement