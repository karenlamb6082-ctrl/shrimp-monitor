@echo off
echo Starting Shrimp Monitor Server...
cd /d E:\openclaw\monitor
python -m http.server 8080
