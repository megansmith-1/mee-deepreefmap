#!/bin/bash
# Setup script to replicate Dockerfile environment on macOS

set -e  # Exit on error

GPMFSTREAM_GIT_HASH=f1a9742

echo "Installing system dependencies via Homebrew..."
# Install system dependencies (equivalent to apt-get install)
brew install git ffmpeg pipx python3.10

echo "Installing uv..."
pip3 install uv

echo "Current directory: $(pwd)"
echo "Expected to be in: /Users/megansmith/Repos/MCP/DeepReefMap/mee-deepreefmap"

# Clone and build gpmfstream (if not already present)
if [ ! -d "gpmfstream" ]; then
    echo "Cloning gpmfstream..."
    git clone https://github.com/hovren/gpmfstream.git
fi

cd gpmfstream
echo "Building gpmfstream..."
pip3.10 install pybind11 setuptools

echo "Checking out specific commit..."
git checkout ${GPMFSTREAM_GIT_HASH}
git submodule update --init

echo "Building wheel..."
python3.10 setup.py bdist_wheel

# Go back to project root
cd ..

echo "Installing project dependencies with uv..."
uv sync --python 3.10 --no-dev --no-cache

echo "Installing gpmfstream wheel..."
# Find the wheel file (name may vary based on Python version and platform)
WHEEL_FILE=$(ls gpmfstream/dist/gpmfstream-*.whl | head -n 1)
if [ -n "$WHEEL_FILE" ]; then
    uv pip install "$WHEEL_FILE"
    echo "Installed: $WHEEL_FILE"
else
    echo "Warning: Could not find gpmfstream wheel file"
fi

echo ""
echo "Setup complete! Your environment should now match the Dockerfile."
echo ""
echo "To run the application:"
echo "  cd src"
echo "  uv run python3 reconstruct.py [arguments]"
