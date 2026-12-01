@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

:: 1. 使用者輸入
:: 2. 日期格式轉換
:: 3. 輸出檔案初始化


set /p "searchpath=請輸入要分析的資料夾（例如 D:\Data）："

set /p "branch=請輸入要使用 (1)逐檔比對 或 (2)日期優先一次走訪："

set /p minSize=請輸入要列出檔案的最小(Min)（bytes）：

set /p maxSize=請輸入要列出檔案的最大(Max)（bytes）： 

set /p start_date=請輸入要查詢起始日期(格式 YYYY MM DD)：

set /p end_date=請輸入要查詢結束日期(格式 YYYY MM DD)： 

echo.
echo [DEBUG] Search Path = !searchpath!
echo [DEBUG] Branch = !branch!
echo [DEBUG] Min Size = !minSize!
echo [DEBUG] Max Size = !maxSize!
echo [DEBUG] Start Date = !start_date!
echo [DEBUG] End Date = !end_date!
echo.



:: ==========================================
:: 輸出檔案初始化
:: ==========================================

set "SEARCH_OUTPUT=%~dp0reachsize_list.txt"

if exist "%~dp0reachsize_list.txt" del "%~dp0reachsize_list.txt"
if exist "%~dp0sorted_size_list.txt" del "%~dp0sorted_size_list.txt"

:: ✅ 檢查目錄是否存在
if not exist "!searchpath!\" (
    echo 錯誤：指定的資料夾不存在。
    pause
    exit /b
)

del reachsize_list.txt 2>nul
del sorted_size_list.txt 2>nul


pushd "!searchpath!"

if errorlevel 1 (
    echo [ERROR] 無法進入指定資料夾！
    pause
    exit /b 1
)

if "!branch!"=="1" (
    
  set "startDate=%start_date: =%"
  set "endDate=%end_date: =%"

  for /r %%i in (*) do (
  		
 		for /f %%d in ('
			powershell -NoProfile -Command "(Get-Item -LiteralPath '%%i').LastWriteTime.ToString('yyyyMMdd')"
		') do (
		
		    rem 取得檔案大小
			set "size=%%~zi"
			
		
			set "modifyDateTime=%%d"

			rem 取得日期部分 YYYYMMDD
			set "modifyDate=!modifyDateTime:~0,8!"
			
			rem DEBUG：顯示檔名、大小、修改日期時間
			echo [CHECK] File: %%~nxi ^| Size: !size! bytes ^| 修改datetime: !modifyDateTime!
			
			
			if "!modifyDate!" GEQ "!startDate!" (
			   if "!modifyDate!" LEQ "!endDate!" (	
			   								  
					if !size! GEQ !minSize! (
					   if !size! LEQ !maxSize! (  
					   
						echo [Writelog] !modifyDate!^|%%~nxi^|%%~zi bytes >> "%~dp0reachsize_list.txt"
						
					)			
				  )
			   )				
		   )
	    )
  )
 rem Branch 1
)else if "!branch!"=="2" (

    echo.
    echo ==========================================
    echo Branch 2 - Date Priority Search
    echo ==========================================

     :: 去除日期前後空白
    for /f "tokens=* delims= " %%A in ("!start_date!") do set "start_date=%%A"
    for /f "tokens=* delims= " %%A in ("!end_date!") do set "end_date=%%A"

    :: 將 YYYY MM DD 轉成 YYYY-MM-DD
    set "startDate=!start_date: =-!"
    set "endDate=!end_date: =-!"

    :: 傳遞 PowerShell 環境變數
	set "SEARCH_ROOT=!searchpath!"
    set "SEARCH_START=!startDate!"
    set "SEARCH_END=!endDate!"
    set "SEARCH_MIN=!minSize!"
    set "SEARCH_MAX=!maxSize!"
	set "SEARCH_OUTPUT=%~dp0reachsize_list.txt"
	
	:: Debug：確認傳遞內容
    echo [DEBUG] SEARCH_ROOT=!SEARCH_ROOT!
    echo [DEBUG] SEARCH_START=!SEARCH_START!
    echo [DEBUG] SEARCH_END=!SEARCH_END!
    echo [DEBUG] SEARCH_MIN=!SEARCH_MIN!
    echo [DEBUG] SEARCH_MAX=!SEARCH_MAX!
    echo [DEBUG] SEARCH_OUTPUT=!SEARCH_OUTPUT!
	
	if not exist "%~dp0search_branch2.ps1" (
        echo [ERROR] 找不到 search_branch2.ps1
        pause
        exit /b 1
    )
		

	powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0search_branch2.ps1"

	
	if errorlevel 1 (
		echo.
		echo [ERROR] PowerShell 執行失敗！
		pause
		exit /b 1
	)
	
	rem Branch 2

)else (
    echo [ERROR] 請輸入 1 或 2
    pause
    exit /b 1
)

popd

echo.
echo ==========================================
echo BAT 執行流程已完成
echo ==========================================

echo Sorting file: "%~dp0reachsize_list.txt"

if exist "%~dp0reachsize_list.txt" (
    echo File exists, content below:
    type "%~dp0reachsize_list.txt"
) else (
    echo ERROR: reachsize_list.txt not found
    pause & exit /b
)




rem 接著排序
sort /R "%~dp0reachsize_list.txt" /o "%~dp0sorted_size_list.txt"
::sort "%~dp0reachsize_list.txt" /R "%~dp0sorted_size_list.txt"


echo.
echo ==========================================
echo Sorted Result
echo ==========================================

echo After sorting, sorted file content:
if exist "%~dp0sorted_size_list.txt" (
    type "%~dp0sorted_size_list.txt"
)


echo.
echo ✅ 完成！已產生自訂義找尋 %~dp0reachsize_list.txt
echo 最新修改日期排序 %~dp0sorted_size_list.txt
pause
