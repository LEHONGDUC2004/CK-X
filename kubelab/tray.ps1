$ErrorActionPreference = 'Continue'
Set-Location -LiteralPath $PSScriptRoot

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

# Single-instance guard
$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, 'Local\KubeLabCKATrayApp', [ref]$createdNew)
if (-not $createdNew) { exit 0 }

$script:AppDir = $PSScriptRoot
$script:CkxDir = Split-Path $PSScriptRoot -Parent
$script:Url = 'http://127.0.0.1:8871/'
$script:RescueUrl = 'http://127.0.0.1:8873/'
$script:CkxUrl = 'http://127.0.0.1:30080/'
$script:StartupLnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'KubeLab CKA Tray.lnk'
$script:LogFile = Join-Path $PSScriptRoot '.state\tray.log'
$script:BusyProc = $null
$script:BusyMode = ''
$script:LabOn = $false
$script:RescueOn = $false
$script:CkxOn = $false
$script:LastHideAt = [DateTime]::MinValue
$script:LastShowAt = [DateTime]::MinValue

function Write-TrayLog([string]$msg) {
    try { Add-Content -LiteralPath $script:LogFile -Value ("[" + (Get-Date -Format 'HH:mm:ss') + "] " + $msg) -Encoding UTF8 } catch {}
}

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class CyberWin32 {
    [DllImport("user32.dll", CharSet=CharSet.Auto)]
    public extern static bool DestroyIcon(IntPtr handle);
    [DllImport("user32.dll")]
    public extern static bool SetForegroundWindow(IntPtr hWnd);
}
"@ -ErrorAction SilentlyContinue

function New-CyberCkaBitmap([string]$mode = 'on', [int]$size = 64) {
    $bmp = New-Object System.Drawing.Bitmap $size, $size
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::Transparent)

    $s = $size / 64.0
    $pts = [System.Drawing.PointF[]]@(
        [System.Drawing.PointF]::new(32*$s, 3*$s),
        [System.Drawing.PointF]::new(57*$s, 17*$s),
        [System.Drawing.PointF]::new(57*$s, 47*$s),
        [System.Drawing.PointF]::new(32*$s, 61*$s),
        [System.Drawing.PointF]::new(7*$s, 47*$s),
        [System.Drawing.PointF]::new(7*$s, 17*$s)
    )

    if ($mode -eq 'on') {
        $c1 = [System.Drawing.ColorTranslator]::FromHtml('#071429')
        $c2 = [System.Drawing.ColorTranslator]::FromHtml('#162654')
        $b1 = [System.Drawing.ColorTranslator]::FromHtml('#00F0FF')
        $b2 = [System.Drawing.ColorTranslator]::FromHtml('#7C3AED')
        $wheelCol = [System.Drawing.ColorTranslator]::FromHtml('#38BDF8')
        $dotCol = [System.Drawing.ColorTranslator]::FromHtml('#00FF9C')
    } elseif ($mode -eq 'busy') {
        $c1 = [System.Drawing.ColorTranslator]::FromHtml('#1F1507')
        $c2 = [System.Drawing.ColorTranslator]::FromHtml('#3B2309')
        $b1 = [System.Drawing.ColorTranslator]::FromHtml('#FDE047')
        $b2 = [System.Drawing.ColorTranslator]::FromHtml('#F97316')
        $wheelCol = [System.Drawing.ColorTranslator]::FromHtml('#FBBF24')
        $dotCol = [System.Drawing.ColorTranslator]::FromHtml('#FDE047')
    } else {
        $c1 = [System.Drawing.ColorTranslator]::FromHtml('#0F1523')
        $c2 = [System.Drawing.ColorTranslator]::FromHtml('#1E293B')
        $b1 = [System.Drawing.ColorTranslator]::FromHtml('#64748B')
        $b2 = [System.Drawing.ColorTranslator]::FromHtml('#475569')
        $wheelCol = [System.Drawing.ColorTranslator]::FromHtml('#94A3B8')
        $dotCol = [System.Drawing.ColorTranslator]::FromHtml('#F43F5E')
    }

    $rect = New-Object System.Drawing.RectangleF(0, 0, $size, $size)
    $bgBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $c1, $c2, 45)
    $g.FillPolygon($bgBrush, $pts)

    $borderBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush($rect, $b1, $b2, 45)
    $borderPen = New-Object System.Drawing.Pen($borderBrush, [float](3.8*$s))
    $borderPen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $g.DrawPolygon($borderPen, $pts)

    $cx = 32*$s; $cy = 24*$s; $rOuter = 11.5*$s
    $wPen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(225, $wheelCol), [float](2.4*$s))
    $wPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $wPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawEllipse($wPen, ($cx - $rOuter), ($cy - $rOuter), ($rOuter*2), ($rOuter*2))
    for ($k = 0; $k -lt 7; $k++) {
        $ang = (-90 + $k * (360.0 / 7.0)) * [Math]::PI / 180.0
        $x1 = $cx + [Math]::Cos($ang) * (3.2*$s)
        $y1 = $cy + [Math]::Sin($ang) * (3.2*$s)
        $x2 = $cx + [Math]::Cos($ang) * (15.0*$s)
        $y2 = $cy + [Math]::Sin($ang) * (15.0*$s)
        $g.DrawLine($wPen, [float]$x1, [float]$y1, [float]$x2, [float]$y2)
    }
    $hubBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $g.FillEllipse($hubBrush, ($cx - 3.2*$s), ($cy - 3.2*$s), (6.4*$s), (6.4*$s))

    $font = New-Object System.Drawing.Font('Segoe UI', [float](13.5*$s), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $txtBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $g.DrawString('CKA', $font, $txtBrush, [System.Drawing.PointF]::new(32.5*$s, 47*$s), $sf)

    $ledBg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(245, 7, 14, 28))
    $g.FillEllipse($ledBg, 44*$s, 44*$s, 18*$s, 18*$s)
    $ledBrush = New-Object System.Drawing.SolidBrush($dotCol)
    $g.FillEllipse($ledBrush, 47*$s, 47*$s, 12*$s, 12*$s)

    $ledBg.Dispose(); $ledBrush.Dispose(); $txtBrush.Dispose(); $sf.Dispose(); $font.Dispose()
    $hubBrush.Dispose(); $wPen.Dispose(); $borderPen.Dispose(); $borderBrush.Dispose(); $bgBrush.Dispose(); $g.Dispose()
    return $bmp
}

function New-CyberIcon([string]$mode = 'on') {
    $bmp = New-CyberCkaBitmap $mode 32
    $hIcon = $bmp.GetHicon()
    $icon = [System.Drawing.Icon]::FromHandle($hIcon).Clone()
    [CyberWin32]::DestroyIcon($hIcon) | Out-Null
    $bmp.Dispose()
    return $icon
}

$icoOn   = New-CyberIcon 'on'
$icoBusy = New-CyberIcon 'busy'
$icoOff  = New-CyberIcon 'off'

function Test-UrlUp([string]$targetUrl) {
    try {
        $port = ([Uri]$targetUrl).Port
        $listeners = [System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
        foreach ($ep in $listeners) {
            if ($ep.Port -eq $port) { return $true }
        }
        return $false
    } catch { return $false }
}

function Open-KubePage([string]$mode = '') {
    $keyPath = Join-Path $script:AppDir '.state\key'
    if (-not (Test-Path -LiteralPath $keyPath)) { return }
    $key = (Get-Content -LiteralPath $keyPath -Raw).Trim()
    if ($key -notmatch '^[a-f0-9]{64}$') { return }
    $target = $script:Url
    if ($mode -eq 'drills')      { $target += 'drills#' + $key }
    elseif ($mode -eq 'kubeadm') { $target += 'kubeadm#' + $key }
    elseif ($mode -eq 'roadmap') { $target += '#' + $key + '/lo-trinh' }
    else { $target += '#' + $key }
    Start-Process -FilePath $target
}

function Open-RescuePage {
    $keyPath = Join-Path $script:AppDir '.state\rescue-key'
    if ($script:RescueOn -and (Test-Path -LiteralPath $keyPath)) {
        $key = (Get-Content -LiteralPath $keyPath -Raw).Trim()
        if ($key -match '^[a-f0-9]{64}$') {
            Start-Process -FilePath ($script:RescueUrl + '#' + $key)
            return
        }
    }
    Run-Bg 'rescue-start' 'powershell.exe' @('-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',(Join-Path $script:AppDir 'rescue.ps1')) $script:AppDir 'Đang bật 12 Bài Chuyên Sâu...' 'Đang khởi động KubeLab Chuyên Sâu (etcd + Gateway API + Control Plane).'
}

function Set-StartupEnabled([bool]$enable) {
    if ($enable) {
        $ws = New-Object -ComObject WScript.Shell
        $sc = $ws.CreateShortcut($script:StartupLnk)
        $sc.TargetPath = 'wscript.exe'
        $sc.Arguments = '"' + (Join-Path $script:AppDir 'tray.vbs') + '"'
        $sc.WorkingDirectory = $script:AppDir
        $sc.Description = 'KubeLab CKA Cyber Control'
        $icoFile = Join-Path $script:AppDir 'kubelab.ico'
        if (Test-Path -LiteralPath $icoFile) { $sc.IconLocation = $icoFile }
        $sc.Save()
    } else {
        if (Test-Path -LiteralPath $script:StartupLnk) { Remove-Item -LiteralPath $script:StartupLnk -Force -ErrorAction SilentlyContinue }
    }
}

# --- Cyberpunk WPF Control Panel ---
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="Manual" Topmost="True" ShowInTaskbar="False" ResizeMode="NoResize"
        Width="376" SizeToContent="Height" FontFamily="Segoe UI">
  <Window.Resources>
    <Style x:Key="CyberBtn" TargetType="Button">
      <Setter Property="Foreground" Value="#E2EEFF"/>
      <Setter Property="Background" Value="#111C33"/>
      <Setter Property="BorderBrush" Value="#253A63"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="11,9"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="HorizontalContentAlignment" Value="Left"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="9" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#182A4D"/>
                <Setter TargetName="bd" Property="BorderBrush" Value="#00E5FF"/>
              </Trigger>
              <Trigger Property="IsPressed" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#0D172B"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="bd" Property="Opacity" Value="0.38"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="PowerBtn" TargetType="Button" BasedOn="{StaticResource CyberBtn}">
      <Setter Property="HorizontalContentAlignment" Value="Center"/>
      <Setter Property="Padding" Value="12,7"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="FontWeight" Value="Bold"/>
    </Style>

    <Style x:Key="DangerBtn" TargetType="Button" BasedOn="{StaticResource CyberBtn}">
      <Setter Property="Background" Value="#26111B"/>
      <Setter Property="BorderBrush" Value="#6B1D36"/>
      <Setter Property="Foreground" Value="#FDA4AF"/>
      <Setter Property="HorizontalContentAlignment" Value="Center"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}"
                    BorderThickness="1" CornerRadius="8" Padding="10,7">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="bd" Property="Background" Value="#3D1426"/>
                <Setter TargetName="bd" Property="BorderBrush" Value="#F43F5E"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False">
                <Setter TargetName="bd" Property="Opacity" Value="0.35"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="CyberCheck" TargetType="CheckBox">
      <Setter Property="Foreground" Value="#94A3B8"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="CheckBox">
            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
              <Border x:Name="box" Width="16" Height="16" CornerRadius="4" Background="#0D1629" BorderBrush="#334E7D" BorderThickness="1.2" Margin="0,0,7,0">
                <Path x:Name="chk" Data="M3,8 L6.5,11.5 L13,4.5" Stroke="#00F0FF" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
              </Border>
              <ContentPresenter VerticalAlignment="Center"/>
            </StackPanel>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="box" Property="Background" Value="#0C2E45"/>
                <Setter TargetName="box" Property="BorderBrush" Value="#00E5FF"/>
                <Setter TargetName="chk" Property="Visibility" Value="Visible"/>
                <Setter Property="Foreground" Value="#E2EEFF"/>
              </Trigger>
              <Trigger Property="IsMouseOver" Value="True">
                <Setter TargetName="box" Property="BorderBrush" Value="#38BDF8"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Border Margin="10" CornerRadius="14" BorderThickness="1.4">
    <Border.BorderBrush>
      <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
        <GradientStop Color="#00F0FF" Offset="0"/>
        <GradientStop Color="#3B82F6" Offset="0.5"/>
        <GradientStop Color="#8B5CF6" Offset="1"/>
      </LinearGradientBrush>
    </Border.BorderBrush>
    <Border.Background>
      <LinearGradientBrush StartPoint="0,0" EndPoint="0.4,1">
        <GradientStop Color="#091020" Offset="0"/>
        <GradientStop Color="#0D162B" Offset="0.6"/>
        <GradientStop Color="#121C36" Offset="1"/>
      </LinearGradientBrush>
    </Border.Background>
    <Border.Effect>
      <DropShadowEffect Color="#00C8FF" BlurRadius="18" ShadowDepth="0" Opacity="0.32"/>
    </Border.Effect>

    <StackPanel>
      <!-- CYBER HEADER WITH CUSTOM VECTOR CKA LOGO -->
      <Border CornerRadius="13,13,0,0" Padding="15,14,14,12" BorderBrush="#1C2D4D" BorderThickness="0,0,0,1">
        <Border.Background>
          <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
            <GradientStop Color="#0E1A35" Offset="0"/>
            <GradientStop Color="#161D3D" Offset="1"/>
          </LinearGradientBrush>
        </Border.Background>
        <Grid>
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="Auto"/>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>

          <Viewbox Width="44" Height="44" Margin="0,0,12,0">
            <Canvas Width="64" Height="64">
              <Polygon Points="32,3 57,17 57,47 32,61 7,47 7,17" StrokeThickness="3">
                <Polygon.Fill>
                  <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                    <GradientStop Color="#07152E" Offset="0"/>
                    <GradientStop Color="#172A5E" Offset="1"/>
                  </LinearGradientBrush>
                </Polygon.Fill>
                <Polygon.Stroke>
                  <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
                    <GradientStop Color="#00F0FF" Offset="0"/>
                    <GradientStop Color="#6366F1" Offset="0.55"/>
                    <GradientStop Color="#A855F7" Offset="1"/>
                  </LinearGradientBrush>
                </Polygon.Stroke>
              </Polygon>
              <Ellipse Canvas.Left="20.5" Canvas.Top="12.5" Width="23" Height="23" Stroke="#38BDF8" StrokeThickness="2.2"/>
              <Line X1="32" Y1="24" X2="32" Y2="8.5" Stroke="#00F0FF" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
              <Line X1="32" Y1="24" X2="44.2" Y2="14.3" Stroke="#00F0FF" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
              <Line X1="32" Y1="24" X2="47.1" Y2="27.4" Stroke="#38BDF8" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
              <Line X1="32" Y1="24" X2="38.7" Y2="38" Stroke="#60A5FA" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
              <Line X1="32" Y1="24" X2="25.3" Y2="38" Stroke="#60A5FA" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
              <Line X1="32" Y1="24" X2="16.9" Y2="27.4" Stroke="#38BDF8" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
              <Line X1="32" Y1="24" X2="19.8" Y2="14.3" Stroke="#00F0FF" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
              <Ellipse Canvas.Left="28.8" Canvas.Top="20.8" Width="6.4" Height="6.4" Fill="#FFFFFF"/>
              <TextBlock Canvas.Left="15" Canvas.Top="40" Width="34" Text="CKA" TextAlignment="Center"
                         FontFamily="Segoe UI" FontSize="12.5" FontWeight="Black" Foreground="#FFFFFF"/>
            </Canvas>
          </Viewbox>

          <StackPanel Grid.Column="1" VerticalAlignment="Center">
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="KUBELAB" FontSize="15.5" FontWeight="Black" Foreground="#F8FAFC"/>
              <Border Margin="7,1,0,1" Padding="6,1" CornerRadius="4" Background="#0A2D42" BorderBrush="#00E5FF" BorderThickness="1">
                <TextBlock Text="CKA · PRO" FontSize="9.5" FontWeight="Bold" Foreground="#00F0FF" VerticalAlignment="Center"/>
              </Border>
            </StackPanel>
            <TextBlock x:Name="TxtSubStatus" Text="Đang kiểm tra trạng thái cụm..." FontSize="11.5" Foreground="#7DD3FC" Margin="0,3,0,0"/>
          </StackPanel>

          <Button x:Name="BtnClose" Grid.Column="2" Content="✕" Width="26" Height="26" VerticalAlignment="Top"
                  Style="{StaticResource CyberBtn}" Padding="0" HorizontalContentAlignment="Center" FontSize="11" Foreground="#94A3B8"/>
        </Grid>
      </Border>

      <!-- SERVICE POWER CARDS -->
      <StackPanel Margin="14,12,14,0">
        <Border CornerRadius="10" Background="#0E172B" BorderBrush="#1F3257" BorderThickness="1" Padding="11,9" Margin="0,0,0,8">
          <Grid>
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <StackPanel VerticalAlignment="Center">
              <StackPanel Orientation="Horizontal">
                <Ellipse x:Name="DotLab" Width="8" Height="8" Fill="#64748B" Margin="0,0,7,0" VerticalAlignment="Center"/>
                <TextBlock Text="KubeLab Engine" FontSize="13" FontWeight="Bold" Foreground="#F1F5F9"/>
              </StackPanel>
              <TextBlock x:Name="TxtLabState" Text="127.0.0.1:8871 · Đang tắt" FontSize="11" Foreground="#94A3B8" Margin="15,2,0,0"/>
            </StackPanel>
            <Button x:Name="BtnToggleLab" Grid.Column="1" Content="BẬT" MinWidth="78" Style="{StaticResource PowerBtn}"/>
          </Grid>
        </Border>

        <Border x:Name="CardCkx" CornerRadius="10" Background="#0E172B" BorderBrush="#1F3257" BorderThickness="1" Padding="11,9">
          <Grid>
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <StackPanel VerticalAlignment="Center">
              <StackPanel Orientation="Horizontal">
                <Ellipse x:Name="DotCkx" Width="8" Height="8" Fill="#64748B" Margin="0,0,7,0" VerticalAlignment="Center"/>
                <TextBlock Text="CK-X Thi thử" FontSize="13" FontWeight="Bold" Foreground="#F1F5F9"/>
              </StackPanel>
              <TextBlock x:Name="TxtCkxState" Text="127.0.0.1:30080 · Đang tắt" FontSize="11" Foreground="#94A3B8" Margin="15,2,0,0"/>
            </StackPanel>
            <Button x:Name="BtnToggleCkx" Grid.Column="1" Content="BẬT" MinWidth="78" Style="{StaticResource PowerBtn}"/>
          </Grid>
        </Border>
      </StackPanel>

      <!-- QUICK LAUNCH SECTION -->
      <StackPanel Margin="14,12,14,0">
        <TextBlock Text="TRUY CẬP NHANH" FontSize="10" FontWeight="Bold" Foreground="#64748B" Margin="2,0,0,7"/>
        <UniformGrid Columns="2" Margin="-3,0,-3,0">
          <Button x:Name="BtnOpenHome"    Margin="3" Style="{StaticResource CyberBtn}" Content="⚡  KubeLab Chính"/>
          <Button x:Name="BtnOpenDrills"  Margin="3" Style="{StaticResource CyberBtn}" Content="🧪  100 Lab Drills"/>
          <Button x:Name="BtnOpenRoadmap" Margin="3" Style="{StaticResource CyberBtn}" Content="📅  Lộ trình 6 tuần"/>
          <Button x:Name="BtnOpenKubeadm" Margin="3" Style="{StaticResource CyberBtn}" Content="🖥  Cụm kubeadm"/>
        </UniformGrid>
        <Button x:Name="BtnOpenRescue" Margin="0,6,0,0" Style="{StaticResource CyberBtn}" HorizontalContentAlignment="Center"
                Background="#1A1838" BorderBrush="#4C3F91" Content="🔥  12 Bài Chuyên Sâu (etcd · Gateway · Rescue :8873)"/>
        <Button x:Name="BtnOpenCkx" Margin="0,6,0,0" Style="{StaticResource CyberBtn}" HorizontalContentAlignment="Center"
                Background="#12213F" BorderBrush="#2E4C85" Content="🎯  Mở CK-X Thi thử (127.0.0.1:30080)"/>
      </StackPanel>

      <!-- FOOTER ACTIONS -->
      <Border Margin="0,12,0,0" Padding="14,11" CornerRadius="0,0,13,13" Background="#080D19" BorderBrush="#1C2D4D" BorderThickness="0,1,0,0">
        <StackPanel>
          <Button x:Name="BtnStopAll" Content="⏻  Tắt toàn bộ + dừng Docker Desktop" Style="{StaticResource DangerBtn}" Margin="0,0,0,9"/>
          <Grid>
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/>
              <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <CheckBox x:Name="ChkStartup" Content="Tự chạy icon cùng Windows" Style="{StaticResource CyberCheck}" VerticalAlignment="Center"/>
            <Button x:Name="BtnExit" Grid.Column="1" Content="Thoát Tray" Style="{StaticResource CyberBtn}"
                    Padding="9,4" FontSize="11.5" Background="Transparent" BorderBrush="#243452" Foreground="#94A3B8"/>
          </Grid>
        </StackPanel>
      </Border>
    </StackPanel>
  </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader $xaml
$win = [Windows.Markup.XamlReader]::Load($reader)

$TxtSubStatus   = $win.FindName('TxtSubStatus')
$DotLab         = $win.FindName('DotLab')
$TxtLabState    = $win.FindName('TxtLabState')
$BtnToggleLab   = $win.FindName('BtnToggleLab')
$CardCkx        = $win.FindName('CardCkx')
$DotCkx         = $win.FindName('DotCkx')
$TxtCkxState    = $win.FindName('TxtCkxState')
$BtnToggleCkx   = $win.FindName('BtnToggleCkx')
$BtnOpenHome    = $win.FindName('BtnOpenHome')
$BtnOpenDrills  = $win.FindName('BtnOpenDrills')
$BtnOpenRoadmap = $win.FindName('BtnOpenRoadmap')
$BtnOpenKubeadm = $win.FindName('BtnOpenKubeadm')
$BtnOpenRescue  = $win.FindName('BtnOpenRescue')
$BtnOpenCkx     = $win.FindName('BtnOpenCkx')
$BtnStopAll     = $win.FindName('BtnStopAll')
$ChkStartup     = $win.FindName('ChkStartup')
$BtnClose       = $win.FindName('BtnClose')
$BtnExit        = $win.FindName('BtnExit')

$ChkStartup.IsChecked = (Test-Path -LiteralPath $script:StartupLnk)

$script:BrushConv = New-Object System.Windows.Media.BrushConverter
function Brush([string]$hex) { return $script:BrushConv.ConvertFromString($hex) }

$tray = New-Object System.Windows.Forms.NotifyIcon
$tray.Icon = $icoOff
$tray.Text = 'KubeLab CKA · Cyber Control'
$tray.Visible = $true

function Position-Panel {
    try {
        $win.UpdateLayout()
        $wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
        $dpi = 1.0
        $src = [System.Windows.PresentationSource]::FromVisual($win)
        if ($src -and $src.CompositionTarget) { $dpi = $src.CompositionTarget.TransformToDevice.M11 }
        $w = if ($win.ActualWidth -gt 0) { $win.ActualWidth } else { 376 }
        $h = if ($win.ActualHeight -gt 0) { $win.ActualHeight } else { 475 }
        $win.Left = [Math]::Max(8, ($wa.Right / $dpi) - $w - 6)
        $win.Top  = [Math]::Max(8, ($wa.Bottom / $dpi) - $h - 4)
    } catch { Write-TrayLog "Position error: $_" }
}

function Show-CyberPanel {
    try {
        Update-UI
        $script:LastShowAt = [DateTime]::UtcNow
        if (-not $win.IsVisible) {
            # Place roughly at bottom-right before showing, then fine-tune with real DPI & height.
            $wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
            $win.Left = [Math]::Max(8, $wa.Right - 386)
            $win.Top  = [Math]::Max(8, $wa.Bottom - 490)
            $win.Show()
            Position-Panel
        }
        $helper = New-Object System.Windows.Interop.WindowInteropHelper($win)
        if ($helper.Handle -ne [IntPtr]::Zero) { [CyberWin32]::SetForegroundWindow($helper.Handle) | Out-Null }
        $win.Activate() | Out-Null
        $win.Focus() | Out-Null
    } catch { Write-TrayLog "Show error: $_" }
}

function Hide-CyberPanel {
    try {
        if ($win.IsVisible) {
            $win.Hide()
            $script:LastHideAt = [DateTime]::UtcNow
        }
    } catch {}
}

$win.Add_Deactivated({
    # Ignore spurious taskbar focus bounce during the first 350ms after opening.
    if (([DateTime]::UtcNow - $script:LastShowAt).TotalMilliseconds -lt 350) { return }
    Hide-CyberPanel
})
$win.Add_KeyDown({ param($s,$e) if ($e.Key -eq 'Escape') { Hide-CyberPanel } })
$BtnClose.Add_Click({ Hide-CyberPanel })

function Set-PowerStyle($btn, [bool]$isOn) {
    if ($isOn) {
        $btn.Content = 'TẮT'
        $btn.Background = Brush '#0B332C'
        $btn.BorderBrush = Brush '#10B981'
        $btn.Foreground = Brush '#6EE7B7'
    } else {
        $btn.Content = 'BẬT'
        $btn.Background = Brush '#102A54'
        $btn.BorderBrush = Brush '#00E5FF'
        $btn.Foreground = Brush '#7DD3FC'
    }
}

function Update-UI {
    $hasCkx = Test-Path -LiteralPath (Join-Path $script:CkxDir 'open-cka.ps1')
    $hasRescue = Test-Path -LiteralPath (Join-Path $script:AppDir 'rescue.ps1')
    $CardCkx.Visibility = if ($hasCkx) { 'Visible' } else { 'Collapsed' }
    $BtnOpenCkx.Visibility = if ($hasCkx) { 'Visible' } else { 'Collapsed' }
    $BtnOpenRescue.Visibility = if ($hasRescue) { 'Visible' } else { 'Collapsed' }

    if ($script:BusyProc -and -not $script:BusyProc.HasExited) {
        $tray.Icon = $icoBusy
        $busyMsg = switch ($script:BusyMode) {
            'start'        { '⚡ Đang khởi động Docker & KubeLab...' }
            'rescue-start' { '⚡ Đang bật 12 Bài Chuyên Sâu (:8873)...' }
            'ckx-start'    { '⚡ Đang khởi động cụm CK-X (:30080)...' }
            'ckx-stop'     { '⏳ Đang dừng container CK-X...' }
            default        { '⏳ Đang tắt hệ thống an toàn...' }
        }
        $tray.Text = 'KubeLab CKA · Đang xử lý...'
        $TxtSubStatus.Text = $busyMsg
        $TxtSubStatus.Foreground = Brush '#FDE047'
        $BtnToggleLab.IsEnabled = $false
        $BtnToggleCkx.IsEnabled = $false
        $BtnStopAll.IsEnabled = $false
        $BtnOpenHome.IsEnabled = $false
        $BtnOpenDrills.IsEnabled = $false
        $BtnOpenRoadmap.IsEnabled = $false
        $BtnOpenKubeadm.IsEnabled = $false
        $BtnOpenRescue.IsEnabled = $false
        $BtnOpenCkx.IsEnabled = $false
        return
    }

    if ($script:BusyProc -and $script:BusyProc.HasExited) {
        $code = $script:BusyProc.ExitCode
        $mode = $script:BusyMode
        $script:BusyProc = $null
        $script:BusyMode = ''
        $upLab = Test-UrlUp $script:Url
        $upRescue = Test-UrlUp $script:RescueUrl
        $upCkx = Test-UrlUp $script:CkxUrl
        if ($mode -eq 'start') {
            if ($upLab) { $tray.ShowBalloonTip(2800, 'KubeLab CKA Online', 'Docker và website KubeLab đã sẵn sàng!', [System.Windows.Forms.ToolTipIcon]::Info) }
            else { $tray.ShowBalloonTip(4000, 'Chưa bật được KubeLab', 'Kiểm tra Docker Desktop (exit ' + $code + ').', [System.Windows.Forms.ToolTipIcon]::Warning) }
        } elseif ($mode -eq 'rescue-start') {
            if ($upRescue) { $tray.ShowBalloonTip(2800, '12 Bài Chuyên Sâu Online', 'Đã mở KubeLab Chuyên Sâu (:8873)!', [System.Windows.Forms.ToolTipIcon]::Info) }
            else { $tray.ShowBalloonTip(4000, 'Chưa bật được Lab Chuyên Sâu', 'Kiểm tra Docker Desktop (exit ' + $code + ').', [System.Windows.Forms.ToolTipIcon]::Warning) }
        } elseif ($mode -eq 'ckx-start') {
            if ($upCkx) { $tray.ShowBalloonTip(2800, 'CK-X Thi thử Online', 'Đã mở cổng 127.0.0.1:30080 thành công!', [System.Windows.Forms.ToolTipIcon]::Info) }
            else { $tray.ShowBalloonTip(4000, 'Chưa bật được CK-X', 'Kiểm tra Docker Desktop (exit ' + $code + ').', [System.Windows.Forms.ToolTipIcon]::Warning) }
        } elseif ($mode -eq 'ckx-stop') {
            $tray.ShowBalloonTip(2500, 'Đã dừng CK-X', 'Các container CK-X đã tắt.', [System.Windows.Forms.ToolTipIcon]::Info)
        } elseif ($mode -eq 'stop' -or $mode -eq 'stopall') {
            $msg = if ($mode -eq 'stopall') { 'Đã tắt KubeLab, CK-X và Docker Desktop.' } else { 'Đã tạm dừng KubeLab và các container lab.' }
            $tray.ShowBalloonTip(2800, 'Đã tắt hệ thống CKA', $msg, [System.Windows.Forms.ToolTipIcon]::Info)
        }
    }

    $script:LabOn = Test-UrlUp $script:Url
    $script:RescueOn = if ($hasRescue) { Test-UrlUp $script:RescueUrl } else { $false }
    $script:CkxOn = if ($hasCkx) { Test-UrlUp $script:CkxUrl } else { $false }

    if ($script:LabOn -or $script:CkxOn -or $script:RescueOn) {
        $tray.Icon = $icoOn
        $TxtSubStatus.Foreground = Brush '#34D399'
        if ($script:LabOn -and $script:CkxOn) {
            $TxtSubStatus.Text = 'ONLINE · KubeLab + CK-X sẵn sàng'
            $tray.Text = 'KubeLab CKA · ONLINE (8871 & 30080)'
        } elseif ($script:LabOn) {
            $TxtSubStatus.Text = 'ONLINE · KubeLab đang hoạt động'
            $tray.Text = 'KubeLab CKA · ONLINE (8871)'
        } else {
            $TxtSubStatus.Text = 'ONLINE · Cụm thi thử đang chạy'
            $tray.Text = 'KubeLab CKA · ONLINE'
        }
    } else {
        $tray.Icon = $icoOff
        $TxtSubStatus.Foreground = Brush '#94A3B8'
        $TxtSubStatus.Text = 'OFFLINE · Bấm BẬT để khởi động'
        $tray.Text = 'KubeLab CKA · OFFLINE (bấm để mở)'
    }

    $DotLab.Fill = if ($script:LabOn) { Brush '#00FF9C' } else { Brush '#F43F5E' }
    $TxtLabState.Text = if ($script:LabOn) { '127.0.0.1:8871 · Đang chạy' } else { '127.0.0.1:8871 · Đang tắt' }
    Set-PowerStyle $BtnToggleLab $script:LabOn
    $BtnToggleLab.IsEnabled = $true

    $DotCkx.Fill = if ($script:CkxOn) { Brush '#00F0FF' } else { Brush '#64748B' }
    $TxtCkxState.Text = if ($script:CkxOn) { '127.0.0.1:30080 · Đang chạy' } else { '127.0.0.1:30080 · Đang tắt' }
    Set-PowerStyle $BtnToggleCkx $script:CkxOn
    $BtnToggleCkx.IsEnabled = $hasCkx

    $BtnOpenHome.IsEnabled    = $script:LabOn
    $BtnOpenDrills.IsEnabled  = $script:LabOn
    $BtnOpenRoadmap.IsEnabled = $script:LabOn
    $BtnOpenKubeadm.IsEnabled = $script:LabOn
    $BtnOpenRescue.IsEnabled  = $hasRescue
    $BtnOpenRescue.Content    = if ($script:RescueOn) { '🔥  Mở 12 Bài Chuyên Sâu (Đang chạy :8873)' } else { '🔥  Bật & mở 12 Bài Chuyên Sâu (etcd · Gateway :8873)' }
    $BtnOpenCkx.IsEnabled     = $script:CkxOn
    $BtnStopAll.IsEnabled     = ($script:LabOn -or $script:CkxOn -or $script:RescueOn)
}

function Run-Bg([string]$mode, [string]$file, [string[]]$argList, [string]$workdir, [string]$tipTitle, [string]$tipBody) {
    if ($script:BusyProc -and -not $script:BusyProc.HasExited) { return }
    $script:BusyMode = $mode
    $tray.ShowBalloonTip(2200, $tipTitle, $tipBody, [System.Windows.Forms.ToolTipIcon]::Info)
    $script:BusyProc = Start-Process -FilePath $file -ArgumentList $argList -WorkingDirectory $workdir -WindowStyle Hidden -PassThru
    $timer.Interval = [TimeSpan]::FromMilliseconds(1100)
    Update-UI
}

function Start-KubeLab {
    Run-Bg 'start' 'powershell.exe' @('-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',(Join-Path $script:AppDir 'launch.ps1')) $script:AppDir 'Đang bật KubeLab CKA...' 'Đang khởi động Docker Desktop và mở website KubeLab.'
}
function Start-Ckx {
    Run-Bg 'ckx-start' 'powershell.exe' @('-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-File',(Join-Path $script:CkxDir 'open-cka.ps1')) $script:CkxDir 'Đang bật CK-X Thi thử...' 'Đang khởi động cụm CK-X trên cổng 30080.'
}
function Stop-Ckx {
    $cmd = "Set-Location '$($script:CkxDir)'; `$env:DOCKER_CONTEXT='desktop-linux'; docker.exe compose stop"
    Run-Bg 'ckx-stop' 'powershell.exe' @('-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-Command',$cmd) $script:CkxDir 'Đang dừng CK-X...' 'Đang tắt các container CK-X.'
}
function Stop-KubeLab([bool]$stopDocker = $false) {
    $pauseFile = Join-Path $script:AppDir 'pause-lab.ps1'
    $cmd = "& '$pauseFile'"
    if ($stopDocker) {
        if (Test-Path -LiteralPath (Join-Path $script:CkxDir 'docker-compose.yaml')) {
            $cmd += "; Set-Location '$($script:CkxDir)'; `$env:DOCKER_CONTEXT='desktop-linux'; docker.exe compose stop 2>`$null"
        }
        $cmd += "; docker.exe desktop stop 2>`$null"
    }
    $m = if ($stopDocker) { 'stopall' } else { 'stop' }
    Run-Bg $m 'powershell.exe' @('-NoProfile','-ExecutionPolicy','Bypass','-WindowStyle','Hidden','-Command',$cmd) $script:AppDir 'Đang tắt hệ thống CKA...' 'Đang dừng server và container an toàn.'
}

$BtnToggleLab.Add_Click({ if ($script:LabOn) { Stop-KubeLab $false } else { Start-KubeLab } })
$BtnToggleCkx.Add_Click({ if ($script:CkxOn) { Stop-Ckx } else { Start-Ckx } })
$BtnStopAll.Add_Click({ Stop-KubeLab $true })

$BtnOpenHome.Add_Click({ Hide-CyberPanel; Open-KubePage '' })
$BtnOpenDrills.Add_Click({ Hide-CyberPanel; Open-KubePage 'drills' })
$BtnOpenRoadmap.Add_Click({ Hide-CyberPanel; Open-KubePage 'roadmap' })
$BtnOpenKubeadm.Add_Click({ Hide-CyberPanel; Open-KubePage 'kubeadm' })
$BtnOpenRescue.Add_Click({ Hide-CyberPanel; Open-RescuePage })
$BtnOpenCkx.Add_Click({ Hide-CyberPanel; Start-Process -FilePath $script:CkxUrl })

$ChkStartup.Add_Click({ Set-StartupEnabled ([bool]$ChkStartup.IsChecked) })
$BtnExit.Add_Click({
    $timer.Stop()
    Hide-CyberPanel
    $win.Close()
    $tray.Visible = $false
    $tray.Dispose()
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.BeginInvokeShutdown([System.Windows.Threading.DispatcherPriority]::Background)
})

# Use MouseUp (not MouseClick) + WPF Dispatcher Invoke for reliable left/right click popup!
$tray.Add_MouseUp({
    param($sender, $e)
    if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Left -or $e.Button -eq [System.Windows.Forms.MouseButtons]::Right) {
        $win.Dispatcher.BeginInvoke([Action]{
            if ($win.IsVisible) { Hide-CyberPanel }
            elseif (([DateTime]::UtcNow - $script:LastHideAt).TotalMilliseconds -gt 240) { Show-CyberPanel }
        }) | Out-Null
    }
})

# Use WPF DispatcherTimer + WPF Dispatcher.Run() so WPF Window renders & handles events smoothly!
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(4000)
$timer.Add_Tick({
    Update-UI
    if (-not $script:BusyProc) { $timer.Interval = [TimeSpan]::FromMilliseconds(4500) }
})

Update-UI
$timer.Start()
Write-TrayLog "Cyber Tray started cleanly."
[System.Windows.Threading.Dispatcher]::Run()
$mutex.ReleaseMutex()
$mutex.Dispose()
