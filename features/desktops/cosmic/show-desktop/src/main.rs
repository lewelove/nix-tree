use std::collections::{HashMap, HashSet};
use std::error::Error;
use std::fs::{self, OpenOptions};
use std::io::Write;
use std::os::fd::{AsFd, FromRawFd, RawFd};
use std::os::unix::net::UnixStream;

use cosmic_protocols::toplevel_info::v1::client::{
    zcosmic_toplevel_handle_v1::{self, ZcosmicToplevelHandleV1},
    zcosmic_toplevel_info_v1::{self, ZcosmicToplevelInfoV1},
};
use cosmic_protocols::toplevel_management::v1::client::zcosmic_toplevel_manager_v1::{
    self, ZcosmicToplevelManagerV1,
};
use wayland_client::backend::ObjectId;
use wayland_client::event_created_child;
use wayland_client::protocol::{
    wl_buffer::WlBuffer,
    wl_compositor::WlCompositor,
    wl_output::{self, WlOutput},
    wl_pointer::{self, WlPointer},
    wl_registry::{self, WlRegistry},
    wl_seat::{self, WlSeat},
    wl_shm::{self, WlShm},
    wl_shm_pool::WlShmPool,
    wl_surface::WlSurface,
};
use wayland_client::{Connection, Dispatch, Proxy, QueueHandle, WEnum};
use wayland_protocols::ext::foreign_toplevel_list::v1::client::{
    ext_foreign_toplevel_handle_v1::{self, ExtForeignToplevelHandleV1},
    ext_foreign_toplevel_list_v1::{self, ExtForeignToplevelListV1},
};
use wayland_protocols::ext::workspace::v1::client::{
    ext_workspace_group_handle_v1::{self, ExtWorkspaceGroupHandleV1},
    ext_workspace_handle_v1::{self, ExtWorkspaceHandleV1},
    ext_workspace_manager_v1::{self, ExtWorkspaceManagerV1},
};
use wayland_protocols::xdg::shell::client::{
    xdg_surface::{self, XdgSurface},
    xdg_toplevel::{self, XdgToplevel},
    xdg_wm_base::{self, XdgWmBase},
};

const BIN_NAME: &str = "cosmic-show-desktop";
const STRIP_WIDTH: i32 = 12;
const BTN_LEFT: u32 = 0x110;

#[derive(Clone, Copy)]
enum Role {
    Host,
    Panel,
}

struct Output {
    _handle: WlOutput,
    name: String,
}

struct Group {
    _handle: ExtWorkspaceGroupHandleV1,
    outputs: HashSet<ObjectId>,
    workspaces: HashSet<ObjectId>,
}

struct Workspace {
    _handle: ExtWorkspaceHandleV1,
    active: bool,
}

struct Toplevel {
    handle: ZcosmicToplevelHandleV1,
    minimized: bool,
    workspaces: HashSet<ObjectId>,
}

struct App {
    panel_registry: Option<WlRegistry>,
    panel_compositor: Option<WlCompositor>,
    panel_shm: Option<WlShm>,
    panel_wm_base: Option<XdgWmBase>,
    panel_seat: Option<WlSeat>,
    panel_pointer: Option<WlPointer>,
    panel_surface: Option<WlSurface>,
    panel_xdg_surface: Option<XdgSurface>,
    panel_toplevel: Option<XdgToplevel>,
    panel_configured: bool,
    panel_buffer: Option<WlBuffer>,
    width: i32,
    height: i32,
    hover: bool,
    minimize_requested: bool,
    redraw_requested: bool,

    host_registry: Option<WlRegistry>,
    toplevel_info: Option<ZcosmicToplevelInfoV1>,
    toplevel_manager: Option<ZcosmicToplevelManagerV1>,
    ext_toplevel_list: Option<ExtForeignToplevelListV1>,
    workspace_manager: Option<ExtWorkspaceManagerV1>,
    outputs: HashMap<ObjectId, Output>,
    toplevels: HashMap<ObjectId, Toplevel>,
    ext_to_cosmic: HashMap<ObjectId, (ExtForeignToplevelHandleV1, ObjectId)>,
    groups: HashMap<ObjectId, Group>,
    workspaces: HashMap<ObjectId, Workspace>,
    host_done: bool,
}

impl App {
    fn new() -> Self {
        Self {
            panel_registry: None,
            panel_compositor: None,
            panel_shm: None,
            panel_wm_base: None,
            panel_seat: None,
            panel_pointer: None,
            panel_surface: None,
            panel_xdg_surface: None,
            panel_toplevel: None,
            panel_configured: false,
            panel_buffer: None,
            width: STRIP_WIDTH,
            height: panel_height_from_env(),
            hover: false,
            minimize_requested: false,
            redraw_requested: false,

            host_registry: None,
            toplevel_info: None,
            toplevel_manager: None,
            ext_toplevel_list: None,
            workspace_manager: None,
            outputs: HashMap::new(),
            toplevels: HashMap::new(),
            ext_to_cosmic: HashMap::new(),
            groups: HashMap::new(),
            workspaces: HashMap::new(),
            host_done: false,
        }
    }

    fn setup_panel_window(&mut self, qh: &QueueHandle<Self>) -> Result<(), Box<dyn Error>> {
        let compositor = self
            .panel_compositor
            .as_ref()
            .ok_or("panel has no wl_compositor")?
            .clone();
        let wm_base = self
            .panel_wm_base
            .as_ref()
            .ok_or("panel has no xdg_wm_base")?
            .clone();
        let surface = compositor.create_surface(qh, ());
        let xdg_surface = wm_base.get_xdg_surface(&surface, qh, ());
        let toplevel = xdg_surface.get_toplevel(qh, ());
        toplevel.set_title("Show Desktop".to_string());
        toplevel.set_app_id(BIN_NAME.to_string());
        toplevel.set_min_size(self.width, self.height);
        toplevel.set_max_size(self.width, self.height);
        surface.commit();
        self.panel_surface = Some(surface);
        self.panel_xdg_surface = Some(xdg_surface);
        self.panel_toplevel = Some(toplevel);
        Ok(())
    }

    fn draw(&mut self, qh: &QueueHandle<Self>) -> Result<(), Box<dyn Error>> {
        let shm = match self.panel_shm.as_ref() {
            Some(shm) => shm.clone(),
            None => return Ok(()),
        };
        let surface = match self.panel_surface.as_ref() {
            Some(surface) => surface.clone(),
            None => return Ok(()),
        };
        if !self.panel_configured {
            return Ok(());
        }
        let width = self.width.max(1);
        let height = self.height.max(1);
        let stride = width * 4;
        let size = stride * height;

        let mut buffer = vec![0u8; size as usize];
        if self.hover {
            buffer.fill(0xCC);
        }

        let path = format!(
            "/dev/shm/{}-{}-{}",
            BIN_NAME,
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .map(|d| d.as_nanos())
                .unwrap_or(0)
        );
        let mut file = OpenOptions::new()
            .read(true)
            .write(true)
            .create_new(true)
            .open(&path)?;
        let _ = fs::remove_file(&path);
        file.write_all(&buffer)?;
        buffer.clear();

        let pool = shm.create_pool(file.as_fd(), size, qh, ());
        let new_buffer =
            pool.create_buffer(0, width, height, stride, wl_shm::Format::Argb8888, qh, ());
        surface.attach(Some(&new_buffer), 0, 0);
        surface.damage(0, 0, width, height);
        surface.commit();
        pool.destroy();
        if let Some(old) = self.panel_buffer.replace(new_buffer) {
            old.destroy();
        }
        Ok(())
    }

    fn target_workspaces(&self) -> HashSet<ObjectId> {
        let active: HashSet<ObjectId> = self
            .workspaces
            .iter()
            .filter(|(_, w)| w.active)
            .map(|(id, _)| id.clone())
            .collect();

        if let Ok(output_name) = std::env::var("COSMIC_PANEL_OUTPUT")
            && !output_name.is_empty()
        {
            let matching_groups: Vec<&Group> = self
                .groups
                .values()
                .filter(|g| {
                    g.outputs
                        .iter()
                        .any(|id| self.outputs.get(id).is_some_and(|o| o.name == output_name))
                })
                .collect();
            let restricted: HashSet<ObjectId> = matching_groups
                .iter()
                .flat_map(|g| g.workspaces.iter().cloned())
                .filter(|id| active.contains(id))
                .collect();
            if !restricted.is_empty() {
                return restricted;
            }
        }

        active
    }

    fn minimize_all(&self, conn: &Connection) -> Result<(), Box<dyn Error>> {
        let manager = match self.toplevel_manager.as_ref() {
            Some(manager) => manager,
            None => return Ok(()),
        };
        let targets = self.target_workspaces();
        let use_all = targets.is_empty();

        let candidates: Vec<&Toplevel> = self
            .toplevels
            .values()
            .filter(|t| use_all || t.workspaces.iter().any(|ws| targets.contains(ws)))
            .collect();
        if candidates.is_empty() {
            return Ok(());
        }

        for t in &candidates {
            if !t.minimized {
                manager.set_minimized(&t.handle);
            }
        }
        conn.flush()?;
        Ok(())
    }
}

fn parse_fd_env(name: &str) -> Option<RawFd> {
    std::env::var(name).ok()?.parse::<RawFd>().ok()
}

fn connection_from_fd(fd: RawFd) -> Result<Connection, Box<dyn Error>> {
    let stream = unsafe { UnixStream::from_raw_fd(fd) };
    Ok(Connection::from_socket(stream)?)
}

fn host_connection() -> Result<Connection, Box<dyn Error>> {
    if let Some(fd) = parse_fd_env("X_PRIVILEGED_WAYLAND_SOCKET") {
        connection_from_fd(fd)
    } else {
        Ok(Connection::connect_to_env()?)
    }
}

fn panel_connection() -> Result<Connection, Box<dyn Error>> {
    if let Some(fd) = parse_fd_env("WAYLAND_SOCKET") {
        connection_from_fd(fd)
    } else {
        Ok(Connection::connect_to_env()?)
    }
}

fn panel_height_from_env() -> i32 {
    let raw = std::env::var("COSMIC_PANEL_SIZE").unwrap_or_default();
    let size = raw.trim().trim_matches('"');
    match size {
        "XS" => 32,
        "S" => 40,
        "M" => 56,
        "L" => 64,
        "XL" => 80,
        other => {
            if let Some(inner) = other
                .strip_prefix("Custom(")
                .and_then(|s| s.strip_suffix(')'))
                .and_then(|s| s.parse::<i32>().ok())
            {
                (inner.max(16) / 4) * 4
            } else {
                40
            }
        }
    }
}

fn minimized_from_state(state: &[u8]) -> bool {
    state
        .chunks_exact(4)
        .any(|chunk| u32::from_ne_bytes(chunk.try_into().unwrap()) == 1)
}

impl Dispatch<WlRegistry, Role> for App {
    fn event(
        state: &mut Self,
        registry: &WlRegistry,
        event: wl_registry::Event,
        role: &Role,
        _: &Connection,
        qh: &QueueHandle<Self>,
    ) {
        let wl_registry::Event::Global {
            name,
            interface,
            version,
        } = event
        else {
            return;
        };

        match role {
            Role::Panel => match interface.as_str() {
                "wl_compositor" => {
                    if state.panel_compositor.is_none() {
                        let compositor: WlCompositor = registry.bind(name, version.min(4), qh, ());
                        state.panel_compositor = Some(compositor);
                    }
                }
                "wl_shm" => {
                    if state.panel_shm.is_none() {
                        let shm: WlShm = registry.bind(name, version.min(1), qh, ());
                        state.panel_shm = Some(shm);
                    }
                }
                "xdg_wm_base" => {
                    if state.panel_wm_base.is_none() {
                        let wm_base: XdgWmBase = registry.bind(name, version.min(2), qh, ());
                        state.panel_wm_base = Some(wm_base);
                    }
                }
                "wl_seat" => {
                    if state.panel_seat.is_none() {
                        let seat: WlSeat = registry.bind(name, version.min(5), qh, ());
                        state.panel_seat = Some(seat);
                    }
                }
                _ => {}
            },
            Role::Host => match interface.as_str() {
                "zcosmic_toplevel_info_v1" => {
                    if state.toplevel_info.is_none() {
                        let info: ZcosmicToplevelInfoV1 =
                            registry.bind(name, version.min(3), qh, ());
                        state.toplevel_info = Some(info);
                    }
                }
                "zcosmic_toplevel_manager_v1" => {
                    if state.toplevel_manager.is_none() {
                        let manager: ZcosmicToplevelManagerV1 =
                            registry.bind(name, version.min(4), qh, ());
                        state.toplevel_manager = Some(manager);
                    }
                }
                "ext_foreign_toplevel_list_v1" => {
                    if state.ext_toplevel_list.is_none() {
                        let list: ExtForeignToplevelListV1 =
                            registry.bind(name, version.min(1), qh, ());
                        state.ext_toplevel_list = Some(list);
                    }
                }
                "ext_workspace_manager_v1" => {
                    if state.workspace_manager.is_none() {
                        let manager: ExtWorkspaceManagerV1 =
                            registry.bind(name, version.min(1), qh, ());
                        state.workspace_manager = Some(manager);
                    }
                }
                "wl_output" => {
                    let output: WlOutput = registry.bind(name, version.min(4), qh, ());
                    state.outputs.insert(
                        output.id(),
                        Output {
                            _handle: output,
                            name: String::new(),
                        },
                    );
                }
                _ => {}
            },
        }
    }
}

impl Dispatch<WlOutput, ()> for App {
    fn event(
        state: &mut Self,
        output: &WlOutput,
        event: wl_output::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        if let wl_output::Event::Name { name } = event
            && let Some(entry) = state.outputs.get_mut(&output.id())
        {
            entry.name = name;
        }
    }
}

impl Dispatch<ExtWorkspaceManagerV1, ()> for App {
    fn event(
        state: &mut Self,
        _manager: &ExtWorkspaceManagerV1,
        event: ext_workspace_manager_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        match event {
            ext_workspace_manager_v1::Event::WorkspaceGroup { workspace_group } => {
                state.groups.insert(
                    workspace_group.id(),
                    Group {
                        _handle: workspace_group,
                        outputs: HashSet::new(),
                        workspaces: HashSet::new(),
                    },
                );
            }
            ext_workspace_manager_v1::Event::Workspace { workspace } => {
                state.workspaces.insert(
                    workspace.id(),
                    Workspace {
                        _handle: workspace,
                        active: false,
                    },
                );
            }
            _ => {}
        }
    }

    event_created_child!(App, ExtWorkspaceManagerV1, [
        ext_workspace_manager_v1::EVT_WORKSPACE_GROUP_OPCODE => (ExtWorkspaceGroupHandleV1, ()),
        ext_workspace_manager_v1::EVT_WORKSPACE_OPCODE => (ExtWorkspaceHandleV1, ()),
    ]);
}

impl Dispatch<ExtWorkspaceGroupHandleV1, ()> for App {
    fn event(
        state: &mut Self,
        group: &ExtWorkspaceGroupHandleV1,
        event: ext_workspace_group_handle_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        let id = group.id();
        match event {
            ext_workspace_group_handle_v1::Event::OutputEnter { output } => {
                if let Some(g) = state.groups.get_mut(&id) {
                    g.outputs.insert(output.id());
                }
            }
            ext_workspace_group_handle_v1::Event::OutputLeave { output } => {
                if let Some(g) = state.groups.get_mut(&id) {
                    g.outputs.remove(&output.id());
                }
            }
            ext_workspace_group_handle_v1::Event::WorkspaceEnter { workspace } => {
                if let Some(g) = state.groups.get_mut(&id) {
                    g.workspaces.insert(workspace.id());
                }
            }
            ext_workspace_group_handle_v1::Event::WorkspaceLeave { workspace } => {
                if let Some(g) = state.groups.get_mut(&id) {
                    g.workspaces.remove(&workspace.id());
                }
            }
            ext_workspace_group_handle_v1::Event::Removed => {
                state.groups.remove(&id);
            }
            _ => {}
        }
    }
}

impl Dispatch<ExtWorkspaceHandleV1, ()> for App {
    fn event(
        state: &mut Self,
        workspace: &ExtWorkspaceHandleV1,
        event: ext_workspace_handle_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        let id = workspace.id();
        match event {
            ext_workspace_handle_v1::Event::State { state: bits } => {
                if let Some(ws) = state.workspaces.get_mut(&id) {
                    ws.active = matches!(
                        bits,
                        WEnum::Value(value)
                            if value.contains(ext_workspace_handle_v1::State::Active)
                    );
                }
            }
            ext_workspace_handle_v1::Event::Removed => {
                state.workspaces.remove(&id);
            }
            _ => {}
        }
    }
}

impl Dispatch<ExtForeignToplevelListV1, ()> for App {
    fn event(
        state: &mut Self,
        _list: &ExtForeignToplevelListV1,
        event: ext_foreign_toplevel_list_v1::Event,
        _: &(),
        _: &Connection,
        qh: &QueueHandle<Self>,
    ) {
        if let ext_foreign_toplevel_list_v1::Event::Toplevel { toplevel } = event
            && let Some(info) = state.toplevel_info.as_ref()
        {
            let cosmic = info.get_cosmic_toplevel(&toplevel, qh, ());
            let cosmic_id = cosmic.id();
            state
                .ext_to_cosmic
                .insert(toplevel.id(), (toplevel, cosmic_id.clone()));
            state.toplevels.insert(
                cosmic_id,
                Toplevel {
                    handle: cosmic,
                    minimized: false,
                    workspaces: HashSet::new(),
                },
            );
        }
    }

    event_created_child!(App, ExtForeignToplevelListV1, [
        ext_foreign_toplevel_list_v1::EVT_TOPLEVEL_OPCODE => (ExtForeignToplevelHandleV1, ()),
    ]);
}

impl Dispatch<ExtForeignToplevelHandleV1, ()> for App {
    fn event(
        state: &mut Self,
        handle: &ExtForeignToplevelHandleV1,
        event: ext_foreign_toplevel_handle_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        if matches!(event, ext_foreign_toplevel_handle_v1::Event::Closed)
            && let Some((_, cosmic_id)) = state.ext_to_cosmic.remove(&handle.id())
        {
            if let Some(t) = state.toplevels.remove(&cosmic_id) {
                t.handle.destroy();
            }
        }
    }
}

impl Dispatch<ZcosmicToplevelInfoV1, ()> for App {
    fn event(
        state: &mut Self,
        _: &ZcosmicToplevelInfoV1,
        event: zcosmic_toplevel_info_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        if let zcosmic_toplevel_info_v1::Event::Done = event {
            state.host_done = true;
        }
    }

    event_created_child!(App, ZcosmicToplevelInfoV1, [
        zcosmic_toplevel_info_v1::EVT_TOPLEVEL_OPCODE => (ZcosmicToplevelHandleV1, ()),
    ]);
}

impl Dispatch<ZcosmicToplevelHandleV1, ()> for App {
    fn event(
        state: &mut Self,
        handle: &ZcosmicToplevelHandleV1,
        event: zcosmic_toplevel_handle_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        let id = handle.id();
        match event {
            zcosmic_toplevel_handle_v1::Event::State { state: bytes } => {
                if let Some(t) = state.toplevels.get_mut(&id) {
                    t.minimized = minimized_from_state(&bytes);
                }
            }
            zcosmic_toplevel_handle_v1::Event::ExtWorkspaceEnter { workspace } => {
                if let Some(t) = state.toplevels.get_mut(&id) {
                    t.workspaces.insert(workspace.id());
                }
            }
            zcosmic_toplevel_handle_v1::Event::ExtWorkspaceLeave { workspace } => {
                if let Some(t) = state.toplevels.get_mut(&id) {
                    t.workspaces.remove(&workspace.id());
                }
            }
            _ => {}
        }
    }
}

impl Dispatch<ZcosmicToplevelManagerV1, ()> for App {
    fn event(
        _: &mut Self,
        _: &ZcosmicToplevelManagerV1,
        _: zcosmic_toplevel_manager_v1::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
    }
}

impl Dispatch<WlSeat, ()> for App {
    fn event(
        state: &mut Self,
        seat: &WlSeat,
        event: wl_seat::Event,
        _: &(),
        _: &Connection,
        qh: &QueueHandle<Self>,
    ) {
        if let wl_seat::Event::Capabilities { capabilities } = event
            && let WEnum::Value(caps) = capabilities
            && caps.contains(wl_seat::Capability::Pointer)
            && state.panel_pointer.is_none()
        {
            state.panel_pointer = Some(seat.get_pointer(qh, ()));
        }
    }
}

impl Dispatch<WlPointer, ()> for App {
    fn event(
        state: &mut Self,
        _: &WlPointer,
        event: wl_pointer::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        match event {
            wl_pointer::Event::Enter { .. } => {
                if !state.hover {
                    state.hover = true;
                    state.redraw_requested = true;
                }
            }
            wl_pointer::Event::Leave { .. } => {
                if state.hover {
                    state.hover = false;
                    state.redraw_requested = true;
                }
            }
            wl_pointer::Event::Button {
                button,
                state: button_state,
                ..
            } => {
                if button == BTN_LEFT
                    && matches!(button_state, WEnum::Value(wl_pointer::ButtonState::Pressed))
                {
                    state.minimize_requested = true;
                }
            }
            _ => {}
        }
    }
}

impl Dispatch<XdgWmBase, ()> for App {
    fn event(
        _state: &mut Self,
        wm_base: &XdgWmBase,
        event: xdg_wm_base::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        if let xdg_wm_base::Event::Ping { serial } = event {
            wm_base.pong(serial);
        }
    }
}

impl Dispatch<XdgSurface, ()> for App {
    fn event(
        state: &mut Self,
        xdg_surface: &XdgSurface,
        event: xdg_surface::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
        if let xdg_surface::Event::Configure { serial } = event {
            xdg_surface.ack_configure(serial);
            state.panel_configured = true;
            state.redraw_requested = true;
        }
    }
}

impl Dispatch<XdgToplevel, ()> for App {
    fn event(
        _: &mut Self,
        _: &XdgToplevel,
        _: xdg_toplevel::Event,
        _: &(),
        _: &Connection,
        _: &QueueHandle<Self>,
    ) {
    }
}

macro_rules! noop_dispatch {
    ($($ty:ty),* $(,)?) => {
        $(
            impl Dispatch<$ty, ()> for App {
                fn event(
                    _: &mut Self,
                    _: &$ty,
                    _: <$ty as Proxy>::Event,
                    _: &(),
                    _: &Connection,
                    _: &QueueHandle<Self>,
                ) {
                }
            }
        )*
    };
}

noop_dispatch!(WlCompositor, WlShm, WlShmPool, WlBuffer, WlSurface);

fn bind_host(
    conn: &Connection,
    app: &mut App,
    queue: &mut wayland_client::EventQueue<App>,
) -> Result<QueueHandle<App>, Box<dyn Error>> {
    let qh = queue.handle();
    let registry = conn.display().get_registry(&qh, Role::Host);
    app.host_registry = Some(registry);
    queue.roundtrip(app)?;
    for _ in 0..4 {
        queue.roundtrip(app)?;
    }
    Ok(qh)
}

fn wait_host_sync(
    queue: &mut wayland_client::EventQueue<App>,
    app: &mut App,
) -> Result<(), Box<dyn Error>> {
    while !app.host_done && !app.toplevels.is_empty() {
        queue.blocking_dispatch(app)?;
    }
    Ok(())
}

fn run_minimize() -> Result<(), Box<dyn Error>> {
    let conn = host_connection()?;
    let mut queue = conn.new_event_queue::<App>();
    let mut app = App::new();
    let _ = bind_host(&conn, &mut app, &mut queue)?;
    wait_host_sync(&mut queue, &mut app)?;
    app.minimize_all(&conn)?;
    queue.roundtrip(&mut app)?;
    Ok(())
}

fn run_status() -> Result<(), Box<dyn Error>> {
    let conn = host_connection()?;
    let mut queue = conn.new_event_queue::<App>();
    let mut app = App::new();
    let _ = bind_host(&conn, &mut app, &mut queue)?;
    wait_host_sync(&mut queue, &mut app)?;
    let targets = app.target_workspaces();
    println!("outputs: {}", app.outputs.len());
    println!("groups: {}", app.groups.len());
    println!("workspaces: {}", app.workspaces.len());
    println!("targets: {targets:?}");
    for (id, t) in &app.toplevels {
        println!(
            "toplevel {id:?} minimized={} workspaces={:?}",
            t.minimized, t.workspaces
        );
    }
    Ok(())
}

fn run_applet() -> Result<(), Box<dyn Error>> {
    let panel_conn = panel_connection()?;
    let mut panel_queue = panel_conn.new_event_queue::<App>();
    let panel_qh = panel_queue.handle();
    let host_conn = host_connection()?;
    let mut host_queue = host_conn.new_event_queue::<App>();
    let host_qh = host_queue.handle();

    let mut app = App::new();
    let panel_registry = panel_conn.display().get_registry(&panel_qh, Role::Panel);
    app.panel_registry = Some(panel_registry);
    panel_queue.roundtrip(&mut app)?;

    let host_registry = host_conn.display().get_registry(&host_qh, Role::Host);
    app.host_registry = Some(host_registry);
    host_queue.roundtrip(&mut app)?;
    for _ in 0..4 {
        host_queue.roundtrip(&mut app)?;
    }
    wait_host_sync(&mut host_queue, &mut app)?;

    app.setup_panel_window(&panel_qh)?;

    loop {
        panel_queue.blocking_dispatch(&mut app)?;

        if app.minimize_requested {
            app.minimize_requested = false;
            host_queue.roundtrip(&mut app)?;
            app.minimize_all(&host_conn)?;
        }

        if app.redraw_requested {
            app.redraw_requested = false;
            app.draw(&panel_qh)?;
        }
    }
}

fn main() -> Result<(), Box<dyn Error>> {
    let args: Vec<String> = std::env::args().collect();
    if args.iter().any(|arg| arg == "--minimize") {
        run_minimize()
    } else if args.iter().any(|arg| arg == "--status") {
        run_status()
    } else {
        run_applet()
    }
}
