# FFI plugin: no C++ code. The prebuilt libXray is unpacked at configure time
# and Flutter copies it into the application bundle.
cmake_minimum_required(VERSION 3.14)
project(flutter_xray LANGUAGES NONE)

if(FLUTTER_TARGET_PLATFORM MATCHES "arm64")
  message(FATAL_ERROR "flutter_xray: assets/windows/libXray.zip contains an x64 library only")
endif()

set(LIBXRAY_ZIP "${CMAKE_CURRENT_SOURCE_DIR}/../assets/windows/libXray.zip")
set(LIBXRAY_DIR "${CMAKE_CURRENT_BINARY_DIR}/libxray")

# Re-run configure whenever the archive is replaced.
set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${LIBXRAY_ZIP}")
file(REMOVE_RECURSE "${LIBXRAY_DIR}")
file(MAKE_DIRECTORY "${LIBXRAY_DIR}")
execute_process(
  COMMAND "${CMAKE_COMMAND}" -E tar xf "${LIBXRAY_ZIP}"
  WORKING_DIRECTORY "${LIBXRAY_DIR}"
  RESULT_VARIABLE LIBXRAY_UNZIP_RESULT
)
if(NOT LIBXRAY_UNZIP_RESULT EQUAL 0)
  message(FATAL_ERROR "flutter_xray: cannot unpack ${LIBXRAY_ZIP}")
endif()

set(flutter_xray_bundled_libraries "${LIBXRAY_DIR}/libXray.dll" PARENT_SCOPE)
