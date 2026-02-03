# Contest App - Quick Start Script
# Run this after setting up Supabase

Write-Host "🎉 Contest App Setup Helper" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Check Flutter installation
Write-Host "Checking Flutter installation..." -ForegroundColor Yellow
$flutterCheck = flutter --version 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Flutter is installed" -ForegroundColor Green
} else {
    Write-Host "❌ Flutter is not installed. Please install Flutter first." -ForegroundColor Red
    Write-Host "Visit: https://flutter.dev/docs/get-started/install" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "Installing dependencies..." -ForegroundColor Yellow
flutter pub get

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Dependencies installed successfully" -ForegroundColor Green
} else {
    Write-Host "❌ Failed to install dependencies" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host "📋 Next Steps:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Set up Supabase:" -ForegroundColor White
Write-Host "   - Create account at https://supabase.com" -ForegroundColor Gray
Write-Host "   - Create new project" -ForegroundColor Gray
Write-Host "   - Copy URL and anon key" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Update config:" -ForegroundColor White
Write-Host "   - Edit: lib\core\config\supabase_config.dart" -ForegroundColor Gray
Write-Host "   - Add your Supabase credentials" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Set up database:" -ForegroundColor White
Write-Host "   - Follow instructions in SETUP.md" -ForegroundColor Gray
Write-Host "   - Run SQL commands in Supabase" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Run the app:" -ForegroundColor White
Write-Host "   flutter run -d chrome" -ForegroundColor Cyan
Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📚 Documentation:" -ForegroundColor Yellow
Write-Host "   - README.md - Project overview" -ForegroundColor Gray
Write-Host "   - SETUP.md - Detailed setup guide" -ForegroundColor Gray
Write-Host "   - NEXT_STEPS.md - What to do next" -ForegroundColor Gray
Write-Host ""
Write-Host "✨ Setup complete! Good luck with your app!" -ForegroundColor Green
Write-Host ""
