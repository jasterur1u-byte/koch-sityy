@echo off
chcp 65001 >nul
where godot >nul 2>nul
if errorlevel 1 (echo Godot 4 не найден. Установи Godot 4 и импортируй папку проекта. & pause & exit /b 1)
godot --editor --path "%~dp0"
