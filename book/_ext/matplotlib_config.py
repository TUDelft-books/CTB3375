import os
from pathlib import Path


def setup(app):
    os.environ["MATPLOTLIBRC"] = str(Path(app.srcdir) / "matplotlibrc")
    return {"parallel_read_safe": True, "parallel_write_safe": True}
