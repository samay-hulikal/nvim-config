# Runs inside Rhino. Executes a script and saves its output and errors for Neovim to read.
# lua/config/rhino.lua fills in @JOB@ and sends a temporary copy of this file to Rhino.
import base64, io, json, os, sys, tokenize, traceback

job = json.loads(base64.b64decode("@JOB@").decode("utf-8"))
target, result_path = job["target"], job["result"]
folder = os.path.dirname(target)


class Tee(io.TextIOBase):
    """Records everything printed, and still shows it in Rhino."""

    def __init__(self, real):
        self.real, self.text = real, []

    def write(self, s):
        self.text.append(s)
        try:
            self.real.write(s)
        except Exception:
            pass
        return len(s)


def is_library(path):
    return any(part in path for part in ("/.rhinocode/", ".app/", "/site-packages/", "/McNeel/"))


def is_user_file(path):
    # Rhino's own libraries can sit below the script's folder (e.g. a script in ~), so leave them out
    return isinstance(path, str) and path.startswith(folder.rstrip(os.sep) + os.sep) and not is_library(path)


def forget_modules(should_forget):
    """Drop imported modules, so the next import reads the file again."""
    for name, module in list(sys.modules.items()):
        try:
            # Folders without an __init__.py have no __file__, only a __path__
            path = getattr(module, "__file__", None) or next(iter(getattr(module, "__path__", [])), None)
            if name != "__main__" and isinstance(path, str) and should_forget(name, path):
                del sys.modules[name]
        except Exception:
            pass


# Pick up edits to helper files next to the script
forget_modules(lambda name, path: is_user_file(path))
modules_before = set(sys.modules)

old_stdout, old_stderr, old_path = sys.stdout, sys.stderr, list(sys.path)
tee = Tee(old_stdout)
error, frames = None, []
sys.path.insert(0, folder)
sys.stdout = sys.stderr = tee
try:
    with tokenize.open(target) as f:
        source = f.read()
    code = compile(source, target, "exec", dont_inherit=True)
    exec(code, {"__name__": "__main__", "__file__": target, "__builtins__": __builtins__})
except SystemExit as e:
    if e.code not in (None, 0):
        error = "SystemExit: %s" % e.code
except BaseException as e:
    if isinstance(e, SyntaxError):
        error = "%s: %s" % (type(e).__name__, e.msg)
    else:
        error = "".join(traceback.format_exception_only(type(e), e)).strip()
    # The first frame is this wrapper
    tb = e.__traceback__.tb_next
    frames = [
        {"file": f.filename, "line": f.lineno, "name": f.name, "user": f.filename == target or is_user_file(f.filename)}
        for f in traceback.extract_tb(tb)
    ]
    if isinstance(e, SyntaxError) and e.filename:
        frames.append({"file": e.filename, "line": e.lineno or 1, "name": "syntax",
                       "user": e.filename == target or is_user_file(e.filename)})
    try:
        old_stdout.write("".join(traceback.format_exception(type(e), e, tb)))
    except Exception:
        pass
finally:
    sys.stdout, sys.stderr, sys.path[:] = old_stdout, old_stderr, old_path
    # Forget the helper files this run imported from anywhere, so another project's
    # module with the same name (such as style) is not reused
    forget_modules(lambda name, path: name not in modules_before and not is_library(path))

try:
    # Write then rename, so Neovim never reads a half-written file
    with open(result_path + ".part", "w", encoding="utf-8") as f:
        json.dump({"output": "".join(tee.text), "error": error, "frames": frames}, f)
    os.replace(result_path + ".part", result_path)
except OSError:
    pass  # Neovim was closed before the script finished
