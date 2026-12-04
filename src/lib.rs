use std::fs;

use zed_extension_api::{
    self as zed, process::Command, settings::LspSettings, LanguageServerId, Result,
};

// the compiler's command that serves the Language Server Protocol
const SERVE: &str = "lsp";

// what earlier versions kept in the work dir: a downloaded server per version and its release catalog
const DOWNLOAD_PREFIX: &str = "mls-";
const DOWNLOAD_CATALOG: &str = "releases.json";

struct MachExtension;

// whether a work dir entry is a download of an earlier version, which nothing starts any more
fn is_download(name: &str) -> bool {
    name.starts_with(DOWNLOAD_PREFIX) || name.starts_with(DOWNLOAD_CATALOG)
}

fn clear_downloads() {
    let Ok(entries) = fs::read_dir(".") else {
        return;
    };
    for entry in entries.flatten() {
        let Ok(name) = entry.file_name().into_string() else {
            continue;
        };
        if !is_download(&name) {
            continue;
        }
        if entry.file_type().is_ok_and(|kind| kind.is_dir()) {
            let _ = fs::remove_dir_all(&name);
        } else {
            let _ = fs::remove_file(&name);
        }
    }
}

// the command that starts the server: the settings' binary, else the compiler on $PATH, with
// the settings' arguments when they give any
fn command_of(
    configured: Option<String>,
    on_path: Option<String>,
    arguments: Option<Vec<String>>,
) -> Result<(String, Vec<String>)> {
    let command = configured.or(on_path).ok_or(
        "mach was not found on $PATH. Install the Mach compiler from \
         https://github.com/briar-systems/mach/releases, or set lsp.mach-lsp.binary.path \
         in Zed settings",
    )?;
    Ok((
        command,
        arguments.unwrap_or_else(|| vec![SERVE.to_string()]),
    ))
}

impl zed::Extension for MachExtension {
    fn new() -> Self {
        clear_downloads();
        MachExtension
    }

    // the server is the installed compiler, so nothing is downloaded
    fn language_server_command(
        &mut self,
        language_server_id: &LanguageServerId,
        worktree: &zed::Worktree,
    ) -> Result<Command> {
        let binary = LspSettings::for_worktree(language_server_id.as_ref(), worktree)
            .ok()
            .and_then(|s| s.binary);
        let (configured, arguments) = match binary {
            Some(binary) => (binary.path, binary.arguments),
            None => (None, None),
        };
        let (command, args) = command_of(configured, worktree.which("mach"), arguments)?;
        Ok(Command {
            command,
            args,
            env: Default::default(),
        })
    }
}

zed::register_extension!(MachExtension);

#[cfg(test)]
mod tests {
    use super::*;

    fn some(text: &str) -> Option<String> {
        Some(text.to_string())
    }

    #[test]
    fn the_compiler_on_path_serves() {
        let (command, args) = command_of(None, some("/usr/bin/mach"), None).unwrap();
        assert_eq!(command, "/usr/bin/mach");
        assert_eq!(args, ["lsp"]);
    }

    #[test]
    fn a_configured_binary_wins() {
        let (command, args) = command_of(some("/opt/mach"), some("/usr/bin/mach"), None).unwrap();
        assert_eq!(command, "/opt/mach");
        assert_eq!(args, ["lsp"]);
    }

    #[test]
    fn configured_arguments_replace_the_default() {
        let given = Some(vec!["lsp".to_string(), "--worker".to_string()]);
        let (_, args) = command_of(None, some("mach"), given).unwrap();
        assert_eq!(args, ["lsp", "--worker"]);
    }

    #[test]
    fn no_compiler_is_an_error_that_names_the_setting() {
        let refused = command_of(None, None, None).unwrap_err();
        assert!(refused.contains("lsp.mach-lsp.binary.path"));
    }

    #[test]
    fn only_earlier_downloads_are_cleared() {
        assert!(is_download("mls-3.3.0"));
        assert!(is_download("mls-3.3.0.partial"));
        assert!(is_download("releases.json"));
        assert!(is_download("releases.json.partial"));
        assert!(!is_download("mach"));
    }
}
