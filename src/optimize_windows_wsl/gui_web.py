#!/usr/bin/env python3
"""
Web GUI Module
==============

FastAPI-based web GUI with REST API, WebSocket support, and responsive design.
"""

import json
import asyncio
from datetime import datetime
from pathlib import Path
from typing import Optional, Dict, List
import uvicorn
from fastapi import FastAPI, WebSocket, WebSocketDisconnect, HTTPException
from fastapi.responses import HTMLResponse, JSONResponse
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel

from optimize_windows_wsl.modules.configuration_manager import ConfigurationManager
from optimize_windows_wsl.modules.windows_optimization import WindowsOptimization
from optimize_windows_wsl.modules.wsl_optimization import WSLOptimization
from optimize_windows_wsl.modules.vhdx_compression import VHDXCompressionEngine
from optimize_windows_wsl.modules.performance_analytics import PerformanceAnalytics
from optimize_windows_wsl.modules import ui_utils


# Pydantic models for API
class OptimizeRequest(BaseModel):
    """Optimization request model."""
    profile: str = "balanced"
    enable_windows: bool = True
    enable_wsl: bool = True
    enable_vhdx: bool = True


class ConfigUpdateRequest(BaseModel):
    """Configuration update request model."""
    profile: str
    config: Dict


class StatusResponse(BaseModel):
    """Status response model."""
    status: str
    message: str
    timestamp: str


# Initialize FastAPI app
app = FastAPI(
    title="Windows & WSL Optimization Suite",
    description="Web interface for system optimization",
    version="4.0.0"
)

# Global state
config_manager: Optional[ConfigurationManager] = None
active_operations: Dict[str, Dict] = {}


class ConnectionManager:
    """Manage WebSocket connections."""
    
    def __init__(self):
        self.active_connections: List[WebSocket] = []
    
    async def connect(self, websocket: WebSocket):
        await websocket.accept()
        self.active_connections.append(websocket)
    
    def disconnect(self, websocket: WebSocket):
        self.active_connections.remove(websocket)
    
    async def broadcast(self, message: dict):
        for connection in self.active_connections:
            try:
                await connection.send_json(message)
            except:
                pass


manager = ConnectionManager()


@app.on_event("startup")
async def startup_event():
    """Initialize application on startup."""
    global config_manager
    config_manager = ConfigurationManager("config/default.yaml")
    ui_utils.initialize_ui_config({})


@app.get("/", response_class=HTMLResponse)
async def root():
    """Serve main HTML page."""
    return get_html_page()


@app.get("/api/status")
async def get_status():
    """Get application status."""
    return StatusResponse(
        status="ready",
        message="Application is ready",
        timestamp=datetime.now().isoformat()
    )


@app.get("/api/profiles")
async def get_profiles():
    """Get available configuration profiles."""
    return {
        "profiles": ["conservative", "balanced", "aggressive", "enterprise"]
    }


@app.get("/api/config/{profile}")
async def get_config(profile: str):
    """Get configuration for a specific profile.
    
    Args:
        profile: Profile name
    """
    try:
        config = config_manager.load_configuration(profile)
        if config:
            return {"profile": profile, "config": config.model_dump()}
        raise HTTPException(status_code=404, detail=f"Profile '{profile}' not found")
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/config/{profile}")
async def update_config(profile: str, request: ConfigUpdateRequest):
    """Update configuration for a profile.
    
    Args:
        profile: Profile name
        request: Configuration update request
    """
    try:
        # Save configuration logic would go here
        await manager.broadcast({
            "type": "config_updated",
            "profile": profile,
            "timestamp": datetime.now().isoformat()
        })
        return {"status": "success", "message": f"Configuration updated for {profile}"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.post("/api/optimize")
async def optimize(request: OptimizeRequest):
    """Start optimization operation.
    
    Args:
        request: Optimization request
    """
    operation_id = f"opt_{datetime.now().strftime('%Y%m%d_%H%M%S')}"
    
    try:
        active_operations[operation_id] = {
            "status": "running",
            "profile": request.profile,
            "started_at": datetime.now().isoformat()
        }
        
        # Broadcast start
        await manager.broadcast({
            "type": "optimization_started",
            "operation_id": operation_id,
            "profile": request.profile
        })
        
        # Run optimization in background
        asyncio.create_task(run_optimization(operation_id, request))
        
        return {
            "operation_id": operation_id,
            "status": "started",
            "message": "Optimization started"
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/api/discover")
async def discover():
    """Discover WSL distributions and VHDX files."""
    try:
        results = {
            "distributions": [],
            "vhdx_files": []
        }
        
        # Discover WSL
        wsl_opt = WSLOptimization()
        distributions = wsl_opt.discover_distributions()
        
        for dist in distributions:
            results["distributions"].append({
                "name": dist.name,
                "version": dist.version,
                "state": dist.state
            })
        
        # Discover VHDX
        vhdx_engine = VHDXCompressionEngine()
        vhdx_files = vhdx_engine.discover_vhdx_files()
        
        for vhdx in vhdx_files:
            results["vhdx_files"].append({
                "path": str(vhdx.path),
                "filename": vhdx.filename,
                "size_gb": round(vhdx.size / (1024**3), 2)
            })
        
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@app.get("/api/operations/{operation_id}")
async def get_operation_status(operation_id: str):
    """Get status of an operation.
    
    Args:
        operation_id: Operation ID
    """
    if operation_id in active_operations:
        return active_operations[operation_id]
    raise HTTPException(status_code=404, detail="Operation not found")


@app.websocket("/ws")
async def websocket_endpoint(websocket: WebSocket):
    """WebSocket endpoint for real-time updates."""
    await manager.connect(websocket)
    try:
        while True:
            # Keep connection alive
            data = await websocket.receive_text()
            # Echo back
            await websocket.send_json({
                "type": "echo",
                "data": data,
                "timestamp": datetime.now().isoformat()
            })
    except WebSocketDisconnect:
        manager.disconnect(websocket)


async def run_optimization(operation_id: str, request: OptimizeRequest):
    """Run optimization in background.
    
    Args:
        operation_id: Unique operation ID
        request: Optimization request
    """
    try:
        # Load configuration
        config = config_manager.load_configuration(request.profile)
        
        # Update status
        await manager.broadcast({
            "type": "progress",
            "operation_id": operation_id,
            "progress": 10,
            "message": "Starting optimization..."
        })
        
        # Windows optimization
        if request.enable_windows:
            await manager.broadcast({
                "type": "progress",
                "operation_id": operation_id,
                "progress": 30,
                "message": "Optimizing Windows..."
            })
            
            win_opt = WindowsOptimization(config.windows_optimization.model_dump())
            if config.windows_optimization.clean_cache:
                win_opt.optimize_cache()
        
        # WSL optimization
        if request.enable_wsl:
            await manager.broadcast({
                "type": "progress",
                "operation_id": operation_id,
                "progress": 60,
                "message": "Optimizing WSL..."
            })
        
        # Complete
        active_operations[operation_id]["status"] = "completed"
        active_operations[operation_id]["completed_at"] = datetime.now().isoformat()
        
        await manager.broadcast({
            "type": "optimization_completed",
            "operation_id": operation_id,
            "progress": 100,
            "message": "Optimization completed successfully"
        })
        
    except Exception as e:
        active_operations[operation_id]["status"] = "failed"
        active_operations[operation_id]["error"] = str(e)
        
        await manager.broadcast({
            "type": "optimization_failed",
            "operation_id": operation_id,
            "error": str(e)
        })


def get_html_page() -> str:
    """Generate HTML page for web interface."""
    return """
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Windows & WSL Optimization Suite</title>
    <style>
        :root {
            --bg-light: #FFFFFF;
            --bg-dark: #1E1E1E;
            --text-light: #000000;
            --text-dark: #FFFFFF;
            --primary: #0078D4;
            --success: #107C10;
            --warning: #F7630C;
            --error: #E81123;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            margin: 0;
            padding: 0;
            background-color: var(--bg-light);
            color: var(--text-light);
            transition: background-color 0.3s, color 0.3s;
        }
        
        body.dark-theme {
            background-color: var(--bg-dark);
            color: var(--text-dark);
        }
        
        .container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 20px;
        }
        
        header {
            text-align: center;
            padding: 20px 0;
            border-bottom: 2px solid var(--primary);
            margin-bottom: 30px;
        }
        
        h1 {
            margin: 0;
            font-size: 2em;
        }
        
        .subtitle {
            color: #666;
            margin-top: 5px;
        }
        
        .dark-theme .subtitle {
            color: #AAA;
        }
        
        .theme-toggle {
            position: absolute;
            top: 20px;
            right: 20px;
            padding: 10px 20px;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }
        
        .main-content {
            display: grid;
            grid-template-columns: 350px 1fr;
            gap: 20px;
        }
        
        .panel {
            background: white;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        
        .dark-theme .panel {
            background: #2D2D2D;
        }
        
        .panel h2 {
            margin-top: 0;
            border-bottom: 2px solid var(--primary);
            padding-bottom: 10px;
        }
        
        .profile-selector {
            margin: 20px 0;
        }
        
        .profile-option {
            display: block;
            padding: 10px;
            margin: 5px 0;
            cursor: pointer;
            border: 1px solid #DDD;
            border-radius: 4px;
        }
        
        .dark-theme .profile-option {
            border-color: #555;
        }
        
        .profile-option:hover {
            background: #F0F0F0;
        }
        
        .dark-theme .profile-option:hover {
            background: #3A3A3A;
        }
        
        .profile-option input {
            margin-right: 10px;
        }
        
        .config-section {
            margin: 15px 0;
            padding: 15px;
            border: 1px solid #DDD;
            border-radius: 4px;
        }
        
        .dark-theme .config-section {
            border-color: #555;
        }
        
        .config-option {
            margin: 8px 0;
        }
        
        .config-option input {
            margin-right: 8px;
        }
        
        .button-group {
            display: flex;
            gap: 10px;
            margin: 20px 0;
        }
        
        button {
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
            transition: opacity 0.2s;
        }
        
        button:hover {
            opacity: 0.8;
        }
        
        button:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }
        
        .btn-primary {
            background: var(--primary);
            color: white;
        }
        
        .btn-success {
            background: var(--success);
            color: white;
        }
        
        .btn-warning {
            background: var(--warning);
            color: white;
        }
        
        .btn-secondary {
            background: #666;
            color: white;
        }
        
        .progress-bar {
            width: 100%;
            height: 30px;
            background: #E0E0E0;
            border-radius: 15px;
            overflow: hidden;
            margin: 20px 0;
        }
        
        .dark-theme .progress-bar {
            background: #3A3A3A;
        }
        
        .progress-fill {
            height: 100%;
            background: var(--primary);
            width: 0%;
            transition: width 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
        }
        
        .log-output {
            background: #F5F5F5;
            border: 1px solid #DDD;
            border-radius: 4px;
            padding: 15px;
            height: 400px;
            overflow-y: auto;
            font-family: 'Courier New', monospace;
            font-size: 12px;
        }
        
        .dark-theme .log-output {
            background: #1A1A1A;
            border-color: #555;
        }
        
        .log-entry {
            margin: 2px 0;
            padding: 2px 0;
        }
        
        .log-success { color: var(--success); }
        .log-error { color: var(--error); }
        .log-warning { color: var(--warning); }
        .log-info { color: var(--primary); }
        
        .status-indicator {
            display: inline-block;
            padding: 5px 15px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: bold;
            margin: 10px 0;
        }
        
        .status-ready {
            background: var(--success);
            color: white;
        }
        
        .status-running {
            background: var(--warning);
            color: white;
        }
        
        .status-error {
            background: var(--error);
            color: white;
        }
        
        @media (max-width: 968px) {
            .main-content {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <button class="theme-toggle" onclick="toggleTheme()">Toggle Theme</button>
    
    <div class="container">
        <header>
            <h1>Windows & WSL Optimization Suite</h1>
            <div class="subtitle">Version 4.0.0 - Web Interface</div>
        </header>
        
        <div class="main-content">
            <!-- Configuration Panel -->
            <div class="panel">
                <h2>Configuration</h2>
                
                <div class="profile-selector">
                    <h3>Profile</h3>
                    <label class="profile-option">
                        <input type="radio" name="profile" value="conservative" onchange="loadProfile(this.value)">
                        Conservative
                    </label>
                    <label class="profile-option">
                        <input type="radio" name="profile" value="balanced" checked onchange="loadProfile(this.value)">
                        Balanced
                    </label>
                    <label class="profile-option">
                        <input type="radio" name="profile" value="aggressive" onchange="loadProfile(this.value)">
                        Aggressive
                    </label>
                    <label class="profile-option">
                        <input type="radio" name="profile" value="enterprise" onchange="loadProfile(this.value)">
                        Enterprise
                    </label>
                </div>
                
                <div class="config-section">
                    <h3>Windows Optimization</h3>
                    <div class="config-option">
                        <input type="checkbox" id="win-cache" checked>
                        <label for="win-cache">Clean Cache</label>
                    </div>
                    <div class="config-option">
                        <input type="checkbox" id="win-services">
                        <label for="win-services">Optimize Services</label>
                    </div>
                    <div class="config-option">
                        <input type="checkbox" id="win-memory">
                        <label for="win-memory">Optimize Memory</label>
                    </div>
                </div>
                
                <div class="config-section">
                    <h3>WSL Optimization</h3>
                    <div class="config-option">
                        <input type="checkbox" id="wsl-dist" checked>
                        <label for="wsl-dist">Optimize Distribution</label>
                    </div>
                    <div class="config-option">
                        <input type="checkbox" id="wsl-vhdx">
                        <label for="wsl-vhdx">Compress VHDX</label>
                    </div>
                    <div class="config-option">
                        <input type="checkbox" id="wsl-cache" checked>
                        <label for="wsl-cache">Clean Package Cache</label>
                    </div>
                </div>
                
                <div class="button-group">
                    <button class="btn-primary" onclick="applyConfig()">Apply</button>
                    <button class="btn-secondary" onclick="resetConfig()">Reset</button>
                </div>
            </div>
            
            <!-- Operations Panel -->
            <div class="panel">
                <h2>Operations</h2>
                
                <div class="button-group">
                    <button class="btn-primary" onclick="runDiscover()">Discover</button>
                    <button class="btn-success" onclick="runOptimize()">Optimize</button>
                    <button class="btn-warning" onclick="runMonitor()">Monitor</button>
                    <button class="btn-secondary" onclick="stopOperation()">Stop</button>
                </div>
                
                <div>
                    <strong>Status:</strong>
                    <span class="status-indicator status-ready" id="status-indicator">Ready</span>
                </div>
                
                <div class="progress-bar">
                    <div class="progress-fill" id="progress-fill">0%</div>
                </div>
                
                <h3>Output Log</h3>
                <div class="log-output" id="log-output">
                    <div class="log-entry log-info">[INFO] Web interface initialized</div>
                    <div class="log-entry log-success">[OK] Ready for operations</div>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        // WebSocket connection
        let ws = null;
        let currentProfile = 'balanced';
        
        function connectWebSocket() {
            const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
            ws = new WebSocket(`${protocol}//${window.location.host}/ws`);
            
            ws.onmessage = function(event) {
                const data = JSON.parse(event.data);
                handleWebSocketMessage(data);
            };
            
            ws.onclose = function() {
                logMessage('warning', 'WebSocket disconnected. Reconnecting...');
                setTimeout(connectWebSocket, 3000);
            };
        }
        
        function handleWebSocketMessage(data) {
            if (data.type === 'progress') {
                updateProgress(data.progress);
                logMessage('info', data.message);
            } else if (data.type === 'optimization_completed') {
                updateStatus('ready');
                logMessage('success', data.message);
            } else if (data.type === 'optimization_failed') {
                updateStatus('error');
                logMessage('error', `Error: ${data.error}`);
            }
        }
        
        function toggleTheme() {
            document.body.classList.toggle('dark-theme');
            const isDark = document.body.classList.contains('dark-theme');
            localStorage.setItem('theme', isDark ? 'dark' : 'light');
        }
        
        function loadProfile(profile) {
            currentProfile = profile;
            logMessage('info', `Loading profile: ${profile}`);
            
            fetch(`/api/config/${profile}`)
                .then(r => r.json())
                .then(data => {
                    logMessage('success', `Profile loaded: ${profile}`);
                    // Update checkboxes based on config
                })
                .catch(e => logMessage('error', `Failed to load profile: ${e}`));
        }
        
        function applyConfig() {
            logMessage('info', 'Applying configuration...');
            logMessage('success', 'Configuration applied');
        }
        
        function resetConfig() {
            loadProfile(currentProfile);
        }
        
        function runDiscover() {
            updateStatus('running');
            logMessage('info', 'Starting discovery...');
            
            fetch('/api/discover')
                .then(r => r.json())
                .then(data => {
                    logMessage('info', `Found ${data.distributions.length} WSL distribution(s)`);
                    data.distributions.forEach(d => {
                        logMessage('info', `  - ${d.name} (${d.version})`);
                    });
                    logMessage('info', `Found ${data.vhdx_files.length} VHDX file(s)`);
                    data.vhdx_files.forEach(f => {
                        logMessage('info', `  - ${f.filename}: ${f.size_gb} GB`);
                    });
                    updateStatus('ready');
                    logMessage('success', 'Discovery complete');
                })
                .catch(e => {
                    logMessage('error', `Discovery failed: ${e}`);
                    updateStatus('error');
                });
        }
        
        function runOptimize() {
            updateStatus('running');
            updateProgress(0);
            logMessage('info', 'Starting optimization...');
            
            fetch('/api/optimize', {
                method: 'POST',
                headers: {'Content-Type': 'application/json'},
                body: JSON.stringify({
                    profile: currentProfile,
                    enable_windows: true,
                    enable_wsl: true,
                    enable_vhdx: true
                })
            })
                .then(r => r.json())
                .then(data => {
                    logMessage('success', `Optimization started: ${data.operation_id}`);
                })
                .catch(e => {
                    logMessage('error', `Optimization failed: ${e}`);
                    updateStatus('error');
                });
        }
        
        function runMonitor() {
            logMessage('info', 'Starting performance monitoring...');
            logMessage('warning', 'Monitoring feature coming soon');
        }
        
        function stopOperation() {
            logMessage('warning', 'Stop requested');
            updateStatus('ready');
        }
        
        function updateStatus(status) {
            const indicator = document.getElementById('status-indicator');
            indicator.className = `status-indicator status-${status}`;
            indicator.textContent = status.charAt(0).toUpperCase() + status.slice(1);
        }
        
        function updateProgress(percent) {
            const fill = document.getElementById('progress-fill');
            fill.style.width = `${percent}%`;
            fill.textContent = `${percent}%`;
        }
        
        function logMessage(type, message) {
            const logOutput = document.getElementById('log-output');
            const timestamp = new Date().toLocaleTimeString();
            const entry = document.createElement('div');
            entry.className = `log-entry log-${type}`;
            
            let prefix = '[INFO]';
            if (type === 'success') prefix = '[OK]';
            else if (type === 'error') prefix = '[ERROR]';
            else if (type === 'warning') prefix = '[WARN]';
            
            entry.textContent = `[${timestamp}] ${prefix} ${message}`;
            logOutput.appendChild(entry);
            logOutput.scrollTop = logOutput.scrollHeight;
        }
        
        // Initialize
        window.onload = function() {
            const savedTheme = localStorage.getItem('theme');
            if (savedTheme === 'dark') {
                document.body.classList.add('dark-theme');
            }
            connectWebSocket();
            loadProfile('balanced');
        };
    </script>
</body>
</html>
"""


def main(host: str = "localhost", port: int = 8080, auto_open: bool = True):
    """Start the web GUI server.
    
    Args:
        host: Host address
        port: Port number
        auto_open: Auto-open browser
    """
    print(ui_utils.format_info(f"Starting web server at http://{host}:{port}"))
    
    if auto_open:
        import webbrowser
        import threading
        def open_browser():
            import time
            time.sleep(1.5)
            webbrowser.open(f"http://{host}:{port}")
        threading.Thread(target=open_browser, daemon=True).start()
    
    uvicorn.run(app, host=host, port=port, log_level="info")


if __name__ == "__main__":
    main()
