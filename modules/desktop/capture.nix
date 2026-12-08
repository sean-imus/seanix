{
  flake.modules.nixos.desktop.programs.gpu-screen-recorder.enable = true;

  flake.modules.homeManager.desktop =
    { lib, pkgs, ... }:
    let
      red = "#e67e80";

      frameScript = pkgs.writeText "recording-frame.py" ''
        import sys

        import cairo
        import gi

        gi.require_version("Gdk", "4.0")
        gi.require_version("Gtk", "4.0")
        gi.require_version("Gtk4LayerShell", "1.0")
        from gi.repository import Gdk, Gtk
        from gi.repository import Gtk4LayerShell as LayerShell

        WIDTH = 2
        output = sys.argv[1]
        region = [int(v) for v in sys.argv[2:6]]


        def draw(_area, cr, width, height):
            cr.set_source_rgb(0xE6 / 255, 0x7E / 255, 0x80 / 255)
            cr.set_line_width(WIDTH)
            if region:
                x, y, w, h = region
                cr.rectangle(x - WIDTH / 2, y - WIDTH / 2, w + WIDTH, h + WIDTH)
            else:
                cr.rectangle(WIDTH / 2, WIDTH / 2, width - WIDTH, height - WIDTH)
            cr.stroke()


        def activate(app):
            window = Gtk.ApplicationWindow(application=app)
            LayerShell.init_for_window(window)
            LayerShell.set_namespace(window, "recording-frame")
            LayerShell.set_layer(window, LayerShell.Layer.OVERLAY)
            LayerShell.set_exclusive_zone(window, -1)
            LayerShell.set_keyboard_mode(window, LayerShell.KeyboardMode.NONE)
            for edge in LayerShell.Edge.TOP, LayerShell.Edge.BOTTOM, LayerShell.Edge.LEFT, LayerShell.Edge.RIGHT:
                LayerShell.set_anchor(window, edge, True)
            for monitor in Gdk.Display.get_default().get_monitors():
                if monitor.get_connector() == output:
                    LayerShell.set_monitor(window, monitor)

            css = Gtk.CssProvider()
            css.load_from_string("window { background: transparent; }")
            Gtk.StyleContext.add_provider_for_display(
                Gdk.Display.get_default(), css, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
            )

            area = Gtk.DrawingArea()
            area.set_draw_func(draw)
            window.set_child(area)
            window.connect("realize", lambda w: w.get_surface().set_input_region(cairo.Region()))
            window.present()


        app = Gtk.Application()
        app.connect("activate", activate)
        app.run(None)
      '';

      frame = pkgs.writeShellApplication {
        name = "recording-frame";
        runtimeEnv = {
          GI_TYPELIB_PATH = lib.makeSearchPath "lib/girepository-1.0" [
            pkgs.gdk-pixbuf
            pkgs.gobject-introspection
            pkgs.glib.out
            pkgs.graphene
            pkgs.gtk4
            pkgs.gtk4-layer-shell
            pkgs.harfbuzz
            pkgs.pango.out
          ];
          LD_PRELOAD = "${pkgs.gtk4-layer-shell}/lib/libgtk4-layer-shell.so";
        };
        text = ''
          exec ${lib.getExe (pkgs.python3.withPackages (ps: [ ps.pygobject3 ]))} ${frameScript} "$@"
        '';
      };

      record = pkgs.writeShellApplication {
        name = "record";
        runtimeInputs = [
          frame
          pkgs.jq
          pkgs.procps
          pkgs.slurp
        ];
        text = ''
          if pkill -INT -f "[g]pu-screen-recorder"; then
            exit 0
          fi

          case "$1" in
            region)
              selection=$(slurp -f '%w %h %x %y %o')
              read -r w h x y output <<<"$selection"
              offset=$(niri msg --json outputs | jq -r --arg o "$output" '.[$o].logical | "\(.x) \(.y)"')
              read -r ox oy <<<"$offset"
              capture=(-w region -region "''${w}x''${h}+$x+$y")
              frame=("$output" $((x - ox)) $((y - oy)) "$w" "$h")
              ;;
            window)
              capture=(-w portal -restore-portal-session yes)
              frame=()
              ;;
            monitor)
              capture=(-w portal -restore-portal-session yes)
              frame=("$(niri msg --json focused-output | jq -r .name)")
              ;;
            *) exit 1 ;;
          esac

          dir="$HOME/Videos/Screencasts"
          mkdir -p "$dir"
          gpu-screen-recorder "''${capture[@]}" -a default_output \
            -o "$dir/$(date '+%Y-%m-%d %H-%M-%S').mp4" &
          recorder=$!

          if [ "$1" != region ]; then
            while kill -0 "$recorder" 2>/dev/null; do
              if niri msg --json casts | jq -e 'any(.is_dynamic_target and .target == {Nothing: {}})' >/dev/null; then
                niri msg action "set-dynamic-cast-$1"
                break
              fi
              sleep 0.2
            done
          fi

          if [ ''${#frame[@]} -gt 0 ]; then
            recording-frame "''${frame[@]}" &
            trap 'kill $! 2>/dev/null || true' EXIT
          fi

          wait "$recorder"
        '';
      };
    in
    {
      home.packages = [ record ];

      wayland.windowManager.niri.settings = {
        screenshot-path = "~/Pictures/Screenshots/%Y-%m-%d %H-%M-%S.png";

        binds = {
          "Mod+C".screenshot = { };
          "Mod+Shift+C".screenshot-window = { };
          "Mod+Ctrl+C".screenshot-screen = { };
          "Mod+Alt+C".spawn = [
            "record"
            "region"
          ];
          "Mod+Alt+Shift+C".spawn = [
            "record"
            "window"
          ];
          "Mod+Alt+Ctrl+C".spawn = [
            "record"
            "monitor"
          ];
        };

        window-rule = {
          match._props.is-window-cast-target = true;
          focus-ring.off = { };
          shadow = {
            on = { };
            softness = 0;
            spread = 2;
            offset._props = {
              x = 0;
              y = 0;
            };
            color = red;
          };
        };
      };

      programs.waybar = {
        settings.main = {
          modules-left = lib.mkAfter [ "custom/recording" ];
          "custom/recording" = {
            exec = "pgrep -f [g]pu-screen-recorder >/dev/null && echo REC || true";
            interval = 1;
            on-click = "record";
            tooltip = false;
          };
        };
        style = lib.mkAfter ''
          #custom-recording { color: ${red}; }
        '';
      };
    };
}
