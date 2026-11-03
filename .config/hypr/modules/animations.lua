---------------------------------------------
---- ANIMATION CONFIGURATION COMPARISON ----
---------------------------------------------

-- This file compares Hyprland's default animations with the current custom configuration.
-- Reference: https://wiki.hypr.land/Configuring/Basics/Variables/
-- Default curves reference: https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/

---------------------------------
---- SECTION 1: ANIMATION TOGGLE
---------------------------------

hl.config({
	animations = {
		enabled = true,
	},
})

---------------------------------
---- SECTION 2: CURVES COMPARISON
---------------------------------

-- DEFAULT CURVES (from Hyprland's built-in defaults):
-- hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
-- hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
-- hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
-- hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
-- hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })
-- hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

-- CURRENT CUSTOM CURVES:
hl.curve("wind", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })
hl.curve("winIn", { type = "bezier", points = { { 0.1, 1.1 }, { 0.1, 1.1 } } })
hl.curve("winOut", { type = "bezier", points = { { 0.3, -0.3 }, { 0, 1 } } })
hl.curve("liner", { type = "bezier", points = { { 1, 1 }, { 1, 1 } } })

---------------------------------
---- SECTION 3: ANIMATION LEAVES
---------------------------------

-- Comparison format:
-- DEFAULT: [leaf name] - [speed] - [curve/spring] - [style]
-- CURRENT: [leaf name] - [speed] - [curve/spring] - [style]

-- -----------------------------------------------
-- LEAF: windows (window open/close animations)
-- -----------------------------------------------
-- DEFAULT: speed = 4.79, spring = "easy", style = not specified
-- CURRENT: speed = 6, bezier = "wind", style = "slide"
hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "wind", style = "slide" })

-- -----------------------------------------------
-- LEAF: windowsIn (window opening animations)
-- -----------------------------------------------
-- DEFAULT: speed = 4.1, spring = "easy", style = "popin 87%"
-- CURRENT: speed = 6, bezier = "winIn", style = "slide"
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "winIn", style = "slide" })

-- -----------------------------------------------
-- LEAF: windowsOut (window closing animations)
-- -----------------------------------------------
-- DEFAULT: speed = 1.49, bezier = "linear", style = "popin 87%"
-- CURRENT: speed = 5, bezier = "winOut", style = "slide"
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "winOut", style = "slide" })

-- -----------------------------------------------
-- LEAF: windowsMove (window movement animations)
-- -----------------------------------------------
-- DEFAULT: Not explicitly defined (uses built-in defaults)
-- CURRENT: speed = 5, bezier = "wind", style = "slide"
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "wind", style = "slide" })

-- -----------------------------------------------
-- LEAF: border (border color transition animations)
-- -----------------------------------------------
-- DEFAULT: speed = 5.39, bezier = "easeOutQuint"
-- CURRENT: speed = 1, bezier = "liner"
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "liner" })

-- -----------------------------------------------
-- LEAF: borderangle (border angle rotation animations)
-- -----------------------------------------------
-- DEFAULT: Not explicitly defined (uses built-in defaults)
-- CURRENT: speed = 30, bezier = "liner", style = "once"
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner", style = "once" })

-- -----------------------------------------------
-- LEAF: fade (general fade animations)
-- -----------------------------------------------
-- DEFAULT: speed = 3.03, bezier = "quick"
-- CURRENT: speed = 10, bezier = "default"
hl.animation({ leaf = "fade", enabled = true, speed = 10, bezier = "default" })

-- -----------------------------------------------
-- LEAF: workspaces (workspace switch animations)
-- -----------------------------------------------
-- DEFAULT: speed = 1.94, bezier = "almostLinear", style = "fade"
-- CURRENT: speed = 5, bezier = "wind"
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "wind" })

---------------------------------
---- SECTION 4: ADDITIONAL LEAVES
---------------------------------

-- These leaves are defined in Hyprland's defaults but not explicitly overridden in the current config.
-- They will use Hyprland's built-in default values.

-- DEFAULT: speed = 10, bezier = "default"
-- hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })

-- DEFAULT: speed = 1.73, bezier = "almostLinear"
-- hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })

-- DEFAULT: speed = 1.46, bezier = "almostLinear"
-- hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })

-- DEFAULT: speed = 3.81, bezier = "easeOutQuint"
-- hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })

-- DEFAULT: speed = 4, bezier = "easeOutQuint", style = "fade"
-- hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })

-- DEFAULT: speed = 1.5, bezier = "linear", style = "fade"
-- hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })

-- DEFAULT: speed = 1.79, bezier = "almostLinear"
-- hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })

-- DEFAULT: speed = 1.39, bezier = "almostLinear"
-- hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })

-- DEFAULT: speed = 1.21, bezier = "almostLinear", style = "fade"
-- hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })

-- DEFAULT: speed = 1.94, bezier = "almostLinear", style = "fade"
-- hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

-- DEFAULT: speed = 7, bezier = "quick"
-- hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })
