#!/bin/bash

# Cross-compiled Linux builds: CMake asks the compiler where the source of the 'std' module is and is given
# libstdc++.modules.json of the build machine's libstdc++, which can be a newer release than the libstdc++ of the
# target that the headers come from (16.2 against 15.2: "no member named 'saturating_add' in namespace 'std'").
# The module source of the target's own libstdc++ is named instead.
STD_MODULES_ARGS=""
if [[ "${target_platform}" == linux-* && "${CONDA_BUILD_CROSS_COMPILATION:-}" == "1" ]]; then
  target_triple="${HOST:-$(${CXX} -dumpmachine)}"
  target_std_cc=$(ls "${BUILD_PREFIX}"/lib/gcc/"${target_triple}"/*/include/c++/bits/std.cc 2>/dev/null | head -n 1)
  if [[ -n "${target_std_cc}" ]]; then
    target_bits_dir=$(dirname "${target_std_cc}")
    cat > "${SRC_DIR}/libstdc++.modules.json" <<MODULES_JSON
{
  "version": 1,
  "revision": 1,
  "modules": [
    { "logical-name": "std", "source-path": "${target_bits_dir}/std.cc", "is-std-library": true },
    { "logical-name": "std.compat", "source-path": "${target_bits_dir}/std.compat.cc", "is-std-library": true }
  ]
}
MODULES_JSON
    STD_MODULES_ARGS="-DCMAKE_CXX_STDLIB_MODULES_JSON=${SRC_DIR}/libstdc++.modules.json"
    echo "std module of the target: ${target_std_cc}"
  fi
fi

if [[ "${CONDA_BUILD_CROSS_COMPILATION:-}" != "1" ]]; then
  if [[ "${target_platform}" == linux* ]]; then
    cmake -B build --preset=linux_conda_raspalib ${CMAKE_ARGS} -DCMAKE_POLICY_VERSION_MINIMUM=3.32
  elif [[ "${target_platform}" == osx-* ]]; then
    cmake -B build --preset=mac_conda_raspalib ${CMAKE_ARGS} -DCMAKE_POLICY_VERSION_MINIMUM=3.32
  fi
else
  if [[ "${target_platform}" == linux* ]]; then
    cmake -B build --preset=linux_conda_raspalib ${CMAKE_ARGS} ${STD_MODULES_ARGS} -DCMAKE_POLICY_VERSION_MINIMUM=3.32
  elif  [[ "${target_platform}" == osx-* ]]; then
    cmake -B build --preset=mac_conda_raspalib ${CMAKE_ARGS} -DCMAKE_POLICY_VERSION_MINIMUM=3.32
  fi
fi

cmake --build build --config Release -v
cmake --install build --config Release -v
