<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String clientVerified = request.getHeader("X-Client-Verified");
    boolean isEmployee = "SUCCESS".equals(clientVerified);
    String serverName = request.getServerName();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>TrustBoundary Plugin Manager</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <style>
        :root {
            --primary-color: #2c3e50;
            --secondary-color: #859097;
            --success-color: #27ae60;
            --danger-color: #e74c3c;
            --warning-color: #f39c12;
        }

        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .navbar {
            background: rgba(255, 255, 255, 0.95) !important;
            backdrop-filter: blur(10px);
            box-shadow: 0 2px 20px rgba(0,0,0,0.1);
        }

        .main-container {
            margin-top: 30px;
            margin-bottom: 50px;
        }

        .card {
            border: none;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
            backdrop-filter: blur(10px);
            background: rgba(255, 255, 255, 0.95);
            transition: transform 0.3s ease;
        }

        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 40px rgba(0,0,0,0.3);
        }

        .card-header {
            background: linear-gradient(135deg, var(--primary-color), var(--secondary-color));
            color: white;
            border-radius: 15px 15px 0 0 !important;
            padding: 20px;
        }

        .status-badge {
            font-size: 0.9em;
            padding: 8px 15px;
            border-radius: 20px;
            font-weight: 600;
        }

        .btn-custom {
            border-radius: 25px;
            padding: 10px 25px;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .btn-custom:hover {
            transform: scale(1.05);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }

        .plugin-item {
            background: #f8f9fa;
            border-radius: 10px;
            padding: 15px;
            margin-bottom: 10px;
            transition: all 0.3s ease;
            border-left: 4px solid var(--secondary-color);
        }

        .plugin-item:hover {
            background: #e9ecef;
            border-left-color: var(--success-color);
        }

        .upload-zone {
            border: 3px dashed var(--secondary-color);
            border-radius: 15px;
            padding: 40px;
            text-align: center;
            background: rgba(52, 152, 219, 0.1);
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .upload-zone:hover {
            border-color: var(--success-color);
            background: rgba(39, 174, 96, 0.1);
        }

        .upload-zone.dragover {
            border-color: var(--success-color);
            background: rgba(39, 174, 96, 0.2);
        }

        .alert-custom {
            border-radius: 10px;
            border: none;
            padding: 15px 20px;
        }

        .feature-icon {
            font-size: 3em;
            color: var(--secondary-color);
            margin-bottom: 15px;
        }

        #loadingSpinner {
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            z-index: 9999;
            display: none;
        }

        .spinner-border-custom {
            width: 3rem;
            height: 3rem;
            border-width: 0.3rem;
        }
    </style>
</head>
<body>
    <!-- Loading Spinner -->
    <div id="loadingSpinner">
        <div class="spinner-border spinner-border-custom text-light" role="status">
            <span class="visually-hidden">Loading...</span>
        </div>
    </div>

    <!-- Navbar -->
    <nav class="navbar navbar-expand-lg navbar-light sticky-top">
        <div class="container">
            <a class="navbar-brand" href="/">
                <i class="fas fa-puzzle-piece me-2"></i>
                <strong>TrustBoundary</strong> Plugin Manager
            </a>
            <div class="d-flex align-items-center">
                <% if (isEmployee) { %>
                    <span class="status-badge bg-success">
                        Authenticated
                    </span>
                <% } else { %>
                    <span class="status-badge bg-warning text-dark">
                        Public Access
                    </span>
                <% } %>
            </div>
        </div>
    </nav>

    <div class="container main-container">
        <% if (isEmployee) { %>
            <!-- Header -->
            <div class="row mb-4">
                <div class="col-12 text-center text-white">
                    <h1 class="display-4 fw-bold mb-3">
                        Plugin Management System
                    </h1>
                    <p class="lead">Extend your application with powerful plugins</p>
                    <p class="small">Connected to: <strong><%= serverName %></strong></p>
                </div>
            </div>

            <!-- Alert Messages -->
            <div id="alertContainer"></div>

            <!-- Access Level Info -->
            <div class="row mb-4">
                <div class="col-12">
                    <div class="card">
                        <div class="card-body p-4">
                            <div class="row align-items-center">
                                <div class="col-md-2 text-center">
                                    <i class="fas fa-shield-alt feature-icon text-success"></i>
                                </div>
                                <div class="col-md-10">
                                    <h4 class="text-success">Employee Portal Access</h4>
                                    <p class="mb-2">You have authenticated via the employee portal with a trusted certificate.</p>
                                    <p class="mb-0"><strong>Permissions:</strong> View all plugins (Upload requires Admin permission)</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row">
                <!-- Upload Plugin Card -->
                <div class="col-md-6 mb-4">
                    <div class="card h-100">
                        <div class="card-header">
                            <h5 class="mb-0">
                                <i class="fas fa-cloud-upload-alt me-2"></i>Upload New Plugin
                            </h5>
                        </div>
                        <div class="card-body">
                            <form id="uploadForm" enctype="multipart/form-data">
                                <div class="upload-zone" id="uploadZone">
                                    <i class="fas fa-cloud-upload-alt" style="font-size: 4em; color: var(--secondary-color); margin-bottom: 20px;"></i>
                                    <h5>Drag & Drop Plugin File</h5>
                                    <p class="text-muted">or click to browse</p>
                                    <input type="file" id="pluginFile" name="plugin" accept=".plugin" class="d-none">
                                    <button type="button" class="btn btn-primary btn-custom mt-3" onclick="document.getElementById('pluginFile').click()">
                                        <i class="fas fa-folder-open me-2"></i>Choose File
                                    </button>
                                </div>
                                <div id="fileInfo" class="mt-3 d-none">
                                    <div class="alert alert-info alert-custom">
                                        <strong>Selected:</strong> <span id="fileName"></span>
                                        <button type="button" class="btn-close float-end" onclick="clearFileSelection()"></button>
                                    </div>
                                    <button type="submit" class="btn btn-success btn-custom w-100">
                                        <i class="fas fa-upload me-2"></i>Upload Plugin
                                    </button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>

                <!-- Available Plugins Card -->
                <div class="col-md-6 mb-4">
                    <div class="card h-100">
                        <div class="card-header">
                            <h5 class="mb-0">
                                <i class="fas fa-box me-2"></i>Available Plugins
                            </h5>
                        </div>
                        <div class="card-body">
                            <div id="pluginsList">
                                <div class="text-center py-4">
                                    <div class="spinner-border text-primary" role="status">
                                        <span class="visually-hidden">Loading...</span>
                                    </div>
                                    <p class="mt-3 text-muted">Loading plugins...</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Installed Plugins -->
            <div class="row">
                <div class="col-12">
                    <div class="card">
                        <div class="card-header">
                            <h5 class="mb-0">
                                <i class="fas fa-check-circle me-2"></i>Installed Plugins
                            </h5>
                        </div>
                        <div class="card-body">
                            <div id="installedPluginsList">
                                <div class="text-center py-4">
                                    <div class="spinner-border text-primary" role="status">
                                        <span class="visually-hidden">Loading...</span>
                                    </div>
                                    <p class="mt-3 text-muted">Loading installed plugins...</p>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        <% } else { %>
            <!-- Unauthorized Access Message -->
            <div class="row">
                <div class="col-lg-8 mx-auto">
                    <div class="card">
                        <div class="card-body text-center p-5">
                            <i class="fas fa-lock" style="font-size: 5em; color: var(--danger-color); margin-bottom: 30px;"></i>
                            <h2 class="text-danger mb-3">Access Denied</h2>
                            <p class="lead text-muted mb-4">This resource requires authentication via the employee portal.</p>
                            <div class="alert alert-warning alert-custom text-start">
                                <strong><i class="fas fa-info-circle me-2"></i>Access Requirements:</strong>
                                <ul class="mt-2 mb-0">
                                    <li>Valid client certificate from trusted CA</li>
                                    <li>Employee portal access (employee.trustboundary.local)</li>
                                </ul>
                            </div>
                            <p class="small text-muted mt-4">Contact your system administrator for access.</p>
                        </div>
                    </div>
                </div>
            </div>
        <% } %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="js/app.js"></script>
</body>
</html>
