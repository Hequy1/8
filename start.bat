@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: 版本信息
set "VERSION=1.0.0"
set "SOFTWARE_NAME=审计销售费用截止测试底稿生成系统"

:menu
cls
color 0B
echo.
echo  ================================================================================
echo.
echo                           ████████╗███████╗██████╗ ███╗   ███╗
echo                           ╚══██╔══╝██╔════╝██╔══██╗████╗ ████║
echo                              ██║   █████╗  ██████╔╝██╔████╔██║
echo                              ██║   ██╔══╝  ██╔══██╗██║╚██╔╝██║
echo                              ██║   ███████╗██║  ██║██║ ╚═╝ ██║
echo                              ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝     ╚═╝
echo.
echo  ================================================================================
echo.
echo     %SOFTWARE_NAME%
echo.
echo     版本: v%VERSION%  •  审计工具箱系列
echo.
echo  -------------------------------------------------------------------------------
echo.
echo     [1] 启动系统（同时运行前端和后端）
echo.
echo     [2] 仅启动后端服务
echo.
echo     [3] 仅启动前端开发服务器
echo.
echo     [4] 构建安装包
echo.
echo     [5] 安装Python依赖
echo.
echo     [6] 查看使用说明
echo.
echo     [0] 退出
echo.
echo  -------------------------------------------------------------------------------
echo.

set /p choice=     请输入选项 [1-6, 0退出]: 

if "%choice%"=="1" goto start_full
if "%choice%"=="2" goto start_backend
if "%choice%"=="3" goto start_frontend
if "%choice%"=="4" goto build_package
if "%choice%"=="5" goto install_deps
if "%choice%"=="6" goto show_help
if "%choice%"=="0" goto end

goto menu

:start_full
cls
color 0A
echo.
echo  ██╗     ██╗██╗   ██╗███████╗███████╗███╗   ██╗
echo  ██║     ██║██║   ██║██╔════╝██╔════╝████╗  ██║
echo  ██║     ██║██║   ██║█████╗  ███████╗██╔██╗ ██║
echo  ██║     ██║╚██╗ ██╔╝██╔══╝  ╚════██║██║╚██╗██║
echo  ███████╗██║ ╚████╔╝ ███████╗███████║██║ ╚████║
echo  ╚══════╝╚═╝  ╚═══╝  ╚══════╝╚══════╝╚═╝  ╚═══╝
echo.
echo  正在启动系统，请稍候...
echo.

:: 检查Python
python --version >nul 2>&1
if errorlevel 1 (
    echo  [错误] 未找到Python 3.8+，请先安装Python
    echo.
    pause
    goto menu
)

:: 检查Node.js
node --version >nul 2>&1
if errorlevel 1 (
    echo  [错误] 未找到Node.js，请先安装Node.js 16+
    echo.
    pause
    goto menu
)

:: 创建模板
echo  [1/4] 检查配置文件...
python server\create_template.py >nul 2>&1

:: 安装后端依赖
echo  [2/4] 安装后端依赖...
pip install flask flask-cors openpyxl pymupdf -q
if errorlevel 1 (
    echo  [警告] 后端依赖安装失败，尝试继续...
)

:: 安装前端依赖
echo  [3/4] 安装前端依赖...
call npm install >nul 2>&1

:: 启动后端
echo  [4/4] 启动服务...
start "审计底稿系统 - 后端服务" cmd /k "title 审计底稿系统 - 后端服务 && color 0B && cd /d %~dp0server && python app.py"

:: 等待后端启动
timeout /t 3 /nobreak >nul

:: 启动前端
call npm run dev >nul 2>&1 &

:: 打开浏览器
start http://localhost:5173

echo.
echo  ================================================================================
echo.
echo   ✓ 系统启动成功！
echo.
echo   请在浏览器中访问: http://localhost:5173
echo.
echo   提示：关闭此窗口不会停止服务
echo   如需停止服务，请关闭标题为"审计底稿系统"的所有窗口
echo.
echo  ================================================================================
echo.
pause
goto menu

:start_backend
cls
color 0A
echo.
echo  正在启动后端服务...
echo.
python server\create_template.py >nul 2>&1
pip install flask flask-cors openpyxl pymupdf -q
start "审计底稿系统 - 后端服务" cmd /k "title 审计底稿系统 - 后端服务 && color 0B && cd /d %~dp0server && python app.py"
echo.
echo  后端服务已在后台启动 (端口 5000)
echo.
pause
goto menu

:start_frontend
cls
color 0A
echo.
echo  正在启动前端服务...
echo.
call npm install >nul 2>&1
call npm run dev
goto menu

:build_package
cls
color 0E
echo.
echo  正在构建安装包，请稍候...
echo.
call build.bat
echo.
pause
goto menu

:install_deps
cls
color 0A
echo.
echo  正在安装Python依赖...
echo.
pip install flask flask-cors openpyxl pymupdf
echo.
set /p install_paddle= 是否安装PaddleOCR增强识别功能? (Y/N): 
if /i "!install_paddle!"=="Y" (
    echo.
    echo  正在安装PaddleOCR（可能需要几分钟）...
    pip install paddlepaddle paddleocr
)
echo.
echo  依赖安装完成
echo.
pause
goto menu

:show_help
cls
if exist "使用说明.md" (
    type "使用说明.md"
) else (
    echo  使用说明文件不存在
)
echo.
pause
goto menu

:end
cls
color 07
echo.
echo  感谢使用！
echo.
exit /b 0
