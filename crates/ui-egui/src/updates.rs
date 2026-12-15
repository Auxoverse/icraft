//! Local update status. This build never checks, downloads, or installs upstream releases.
use crate::i18n::tr;
use std::ffi::OsStr;

const DISABLED: &str = "App updates are disabled for this local build. Install a new local build manually.";

#[derive(Default)]
pub struct Updates {
    open: bool,
}

impl Updates {
    /// Preserve the startup API without reading or resuming an old upstream update.
    pub fn startup(&mut self) {}

    /// Show local status only; this action never starts a worker or a network request.
    pub fn check(&mut self, _ctx: &egui::Context) {
        self.open = true;
    }

    /// Update status cannot install anything or interrupt the person's current work.
    pub fn show(&mut self, ctx: &egui::Context, _safe_to_install: bool) -> bool {
        if self.open {
            egui::Window::new(tr("App updates"))
                .open(&mut self.open)
                .collapsible(false)
                .resizable(false)
                .anchor(egui::Align2::CENTER_CENTER, egui::Vec2::ZERO)
                .default_width(440.0)
                .max_width((ctx.content_rect().width() - 32.0).max(160.0))
                .show(ctx, |ui| {
                    ui.label(tr("App updates are disabled for this local build. Install a new local build manually."));
                });
        }
        false
    }

    /// Preserve normal shutdown without launching an installation or restart helper.
    pub fn finish(&mut self) {}
}

/// Reject legacy update-helper launches before any path arguments can be opened by the app.
/// No update records are read and no installer or replacement executable is started.
pub fn finish_helper() -> Option<Result<(), String>> {
    reject_update_helper(std::env::args_os().nth(1).as_deref())
}

fn reject_update_helper(first: Option<&OsStr>) -> Option<Result<(), String>> {
    first.filter(|arg| *arg == OsStr::new("--finish-update")).map(|_| Err(DISABLED.to_string()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn legacy_installation_helpers_are_refused_without_reading_their_arguments() {
        let result = reject_update_helper(Some(OsStr::new("--finish-update")));
        assert!(matches!(result, Some(Err(message)) if message == DISABLED));
    }

    #[test]
    fn normal_starts_and_file_opens_are_left_to_the_application() {
        for arg in [None, Some(OsStr::new("--version")), Some(OsStr::new("example.cany"))] {
            assert!(reject_update_helper(arg).is_none());
        }
    }
}
