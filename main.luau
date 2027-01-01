-- === Hàm Import file từ module === --

-- Link file module
local Base_Url = "https://raw.githubusercontent.com/dinhtrantien3-netizen/Kaitun-V4/refs/heads/main/modules/"

-- Bộ nhớ tạm để không tải trùng file
local ModuleCache = {}

local function Import(fileName, bustCache)
  -- Nếu đã tải rồi thì trả về luôn
  if ModuleCache[fileName] and not bustCache then
      return ModuleCache[fileName]
  end

  -- Đang test tránh bị lỗi cache
  local url = Base_Url .. fileName
  if bustCache then
      url ..= "?t=" .. tostring(math.floor(os.clock()*1000))
  end

  -- Tải nội dung file dưới dạng chuỗi
  local fetchOk, source = pcall(function()
      return game:HttpGet(url, true)
  end)
  if not fetchOk or type(source) ~= "string" or source == "" then
      error("[Import] không tải được file")
  end

  -- Biên dịch chuỗi code thành function
  local chunk, compileErr = loadstring(source, "@"..fileName)
  if not chunk then
      error("[Import] lỗi cú pháp trong "..fileName)
  end

  -- Chạy function để lấy giá trị
  local runOk, result = pcall(chunk)
  if not runOk then
      error("[Import] lỗi khi chạy "..fileName)
  end
  if not result then
      warn("[Import] Cảnh báo: "..fileName.." không có return ở cuối")
  end

  -- Lưu vào cache và trả về giá trị
  ModuleCache[fileName] = result
  return result
end

-- === Bắt đầu Import các file === --
local Movement = Import("movement.luau", true)

-- === Table Config tọa độ === --
Main_CFrame = {
  NPC = CFrame.new(3030.27393, 2280.65796, -7319.98242)
}

-- === Vòng lặp chính === --
local targetCF = Main_CFrame.NPC
local startTime = os.clock()
local arrived = false

while (os.clock() - startTime) < 30 do
  arrived = Movement:MoveToStatic(targetCF, 200, true)
  if arrived then
    print("Đã đến vị trí mục tiêu")
    break
  end
  task.wait(0.15)
end