# Test Server for Vape Tracker PWA
# This script starts a simple HTTP server to test the PWA locally
# Service Workers require HTTPS or localhost to function properly

# Configuration
$port = 8080
$rootPath = Get-Location
$serverUrl = "http://localhost:$port"

Write-Host "Vape Tracker PWA Test Server" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Green
Write-Host ""

# Check if port is available
try {
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Parse("127.0.0.1"), $port)
    $listener.Start()
    $listener.Stop()
} catch {
    Write-Host "Port $port is already in use. Please choose a different port." -ForegroundColor Red
    Write-Host "You can modify the `$port variable in this script." -ForegroundColor Yellow
    exit 1
}

Write-Host "Port $port is available" -ForegroundColor Green
Write-Host "Starting server..." -ForegroundColor Cyan
Write-Host "Serving files from: $rootPath" -ForegroundColor Cyan
Write-Host ""

# Check Windows Firewall
Write-Host "Checking Windows Firewall..." -ForegroundColor Yellow
try {
    $firewallRule = Get-NetFirewallRule -DisplayName "Vape Tracker Test Server" -ErrorAction SilentlyContinue
    if (-not $firewallRule) {
        Write-Host "Windows Firewall may block external connections" -ForegroundColor Yellow
        Write-Host "   Run as Administrator and execute:" -ForegroundColor White
        Write-Host "   New-NetFirewallRule -DisplayName 'Vape Tracker Test Server' -Direction Inbound -Protocol TCP -LocalPort $port -Action Allow" -ForegroundColor Cyan
    } else {
        Write-Host "Firewall rule exists" -ForegroundColor Green
    }
} catch {
    Write-Host "Could not check firewall status" -ForegroundColor Yellow
}
Write-Host ""

# Function to get MIME type based on file extension
function Get-MimeType {
    param([string]$FilePath)
    
    $extension = [System.IO.Path]::GetExtension($FilePath).ToLower()
    
    $mimeTypes = @{
        '.html' = 'text/html'
        '.htm'  = 'text/html'
        '.css'  = 'text/css'
        '.js'   = 'application/javascript'
        '.json' = 'application/json'
        '.png'  = 'image/png'
        '.jpg'  = 'image/jpeg'
        '.jpeg' = 'image/jpeg'
        '.gif'  = 'image/gif'
        '.svg'  = 'image/svg+xml'
        '.ico'  = 'image/x-icon'
        '.txt'  = 'text/plain'
        '.xml'  = 'application/xml'
    }
    
    if ($mimeTypes.ContainsKey($extension)) {
        return $mimeTypes[$extension]
    }
    
    return 'application/octet-stream'
}

# Function to handle HTTP requests
function Handle-Request {
    param([System.Net.HttpListenerContext]$Context)
    
    $request = $Context.Request
    $response = $Context.Response
    
    $url = $request.Url.LocalPath
    if ($url -eq "/") {
        $url = "/index.html"
    }
    
    $filePath = Join-Path $rootPath $url.TrimStart('/')
    
    Write-Host "$(Get-Date -Format 'HH:mm:ss') - $($request.HttpMethod) $url" -ForegroundColor White
    
    if (Test-Path $filePath -PathType Leaf) {
        try {
            $content = [System.IO.File]::ReadAllBytes($filePath)
            $mimeType = Get-MimeType -FilePath $filePath
            
            $response.ContentType = $mimeType
            $response.ContentLength64 = $content.Length
            $response.OutputStream.Write($content, 0, $content.Length)
            $response.StatusCode = 200
            
            Write-Host "  200 - $($content.Length) bytes" -ForegroundColor Green
        } catch {
            $response.StatusCode = 500
            $errorMessage = "Internal Server Error: $($_.Exception.Message)"
            $errorBytes = [System.Text.Encoding]::UTF8.GetBytes($errorMessage)
            $response.OutputStream.Write($errorBytes, 0, $errorBytes.Length)
            
            Write-Host "  500 - Error reading file" -ForegroundColor Red
        }
    } else {
        $response.StatusCode = 404
        $notFoundMessage = "File not found: $url"
        $notFoundBytes = [System.Text.Encoding]::UTF8.GetBytes($notFoundMessage)
        $response.OutputStream.Write($notFoundBytes, 0, $notFoundBytes.Length)
        
        Write-Host "  404 - File not found" -ForegroundColor Red
    }
    
    $response.Close()
}

# Get local IP address for network access
$localIP = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.IPAddress -like "192.168.*" -or $_.IPAddress -like "10.*" -or $_.IPAddress -like "172.*"} | Select-Object -First 1).IPAddress

if (-not $localIP) {
    $localIP = "127.0.0.1"
    Write-Host "Could not detect local network IP, using localhost only" -ForegroundColor Yellow
}

# Create HTTP listener
$listener = [System.Net.HttpListener]::new()

# Try to bind to network interface first, fall back to localhost only if denied
try {
    $listener.Prefixes.Add("http://$localIP`:$port/")
    $listener.Prefixes.Add("http://localhost:$port/")
    Write-Host "Local access: http://localhost:$port" -ForegroundColor Cyan
    Write-Host "Network access: http://$localIP`:$port" -ForegroundColor Cyan
} catch {
    Write-Host "Could not bind to network interface (requires admin rights)" -ForegroundColor Yellow
    Write-Host "Falling back to localhost only" -ForegroundColor Yellow
    $listener.Prefixes.Add("http://localhost:$port/")
    Write-Host "Local access: http://localhost:$port" -ForegroundColor Cyan
    Write-Host "Network access: Requires running as Administrator" -ForegroundColor Red
}

try {
    $listener.Start()
    Write-Host "Server started successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "To test on your iPhone:" -ForegroundColor Yellow
    Write-Host "   1. Make sure your phone is on the same WiFi network" -ForegroundColor White
    Write-Host "   2. Use the network IP address shown above" -ForegroundColor White
    Write-Host "   3. Visit: http://$localIP`:$port (NOT https://)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "To test locally:" -ForegroundColor Yellow
    Write-Host "   Open: $serverUrl" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Red
    Write-Host ""
    
    # Main server loop
    while ($listener.IsListening) {
        try {
            $context = $listener.GetContext()
            Handle-Request -Context $context
        }
        catch {
            if ($_.Exception.Message -notlike "*The operation was canceled*") {
                Write-Host "Error handling request: $($_.Exception.Message)" -ForegroundColor Red
            }
        }
    }
}
catch {
    Write-Host "Failed to start server: $($_.Exception.Message)" -ForegroundColor Red
}

# Cleanup when done
if ($listener.IsListening) {
    $listener.Stop()
}
$listener.Close()
Write-Host ""
Write-Host "Server stopped" -ForegroundColor Yellow 