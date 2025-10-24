# ===========================================================
# draw_orbitals_batch_nogui.tcl
# 适用于无 GUI 环境（如 WSL1）
# 功能：
#   - 批量读取所有 .cub 文件
#   - 显示分子 (CPK) + 轨道等值面
#   - 自动保存两个视角（正视图 / y轴视图）
# ===========================================================

# --- 输入结构文件（请确保 coord.xyz 在当前目录） ---
set xyzfile "coord.xyz"

# --- 搜索 .cub 文件 ---
set cubefiles [glob -nocomplain *.cub]

# --- 检查是否找到文件 ---
if {[llength $cubefiles] == 0} {
    puts "❌ 未找到任何 .cub 文件！"
    exit
}

puts "✅ 找到 [llength $cubefiles] 个 .cub 文件:"
puts $cubefiles

# --- 加载分子结构并设为 CPK 样式 ---
mol new $xyzfile type xyz waitfor all
mol delrep 0 0
mol representation CPK 1.0 0.3 12.0 12.0
mol color Name
mol addrep 0

# --- 通用显示设置 ---
display projection Orthographic
display background white
color Display Background white
display depthcue off
axes location Off

# --- 参数设置 ---
set isovalue 0.03
set delaytime 500   ;# 延迟防止渲染未完成
set format "tga"    ;# 保存格式，可改为 tga/jpg/png

# --- 遍历所有 .cub 文件 ---
foreach cubefile $cubefiles {
    puts "\n=== 正在处理文件: $cubefile ==="

    set basename [file rootname $cubefile]

    # 加载 cube 文件
    mol new $cubefile type cube waitfor all

    # --- 正相（红） ---
    mol addrep top
    mol modstyle 0 top Isosurface $isovalue 0 0 0 1
    mol modcolor 0 top ColorID 0

    # --- 负相（蓝） ---
    mol addrep top
    mol modstyle 1 top Isosurface -$isovalue 0 0 0 1
    mol modcolor 1 top ColorID 1

    after $delaytime

    # --- 保存正视图 ---
    set frontfile "${basename}_top.$format"
    render TachyonInternal $frontfile
    puts "💾 已保存正视图：$frontfile"

    # --- 保存 Y轴旋转视图 ---
    rotate x by 90
    after $delaytime
    set xfile "${basename}_side.$format"
    render TachyonInternal $xfile
    puts "💾 已保存 X轴视图：$xfile"

    # 恢复角度
    rotate x by -90

    # 删除 cube 模型，为下一个文件准备
    mol delete top
}

puts "\n🎉 所有 .cub 文件处理完成！"
exit
