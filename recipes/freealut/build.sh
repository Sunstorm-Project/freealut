PKG_CODE="SSToalut"
VERSION="1.1.0"
URL="https://github.com/vancegroup/freealut/archive/refs/tags/freealut_1_1_0.tar.gz"
SHA256=""

build_freealut() {
    banner "Building: freealut ${VERSION}"
    local staging_destination="${STAGING}/freealut"
    local source_directory="${WORK}/freealut-freealut_1_1_0"
    local build_directory="${WORK}/freealut-build"
    rm -rf "$staging_destination" "${source_directory}" "${build_directory}"

    ensure_deps freealut

    download "${URL}" "${SOURCES}/freealut-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/freealut-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/freealut-${VERSION}.tar.gz"

    mkdir -p "${build_directory}"
    cd "${build_directory}"

    log "  Configuring freealut with cmake..."
    cmake \
        -DCMAKE_SYSTEM_NAME=SunOS \
        -DCMAKE_C_COMPILER="${CC}" \
        -DCMAKE_CXX_COMPILER="${CXX}" \
        -DCMAKE_FIND_ROOT_PATH="${SYSROOT};${SYSROOT}${PREFIX}" \
        -DCMAKE_FIND_ROOT_PATH_MODE_PROGRAM=NEVER \
        -DCMAKE_FIND_ROOT_PATH_MODE_LIBRARY=ONLY \
        -DCMAKE_FIND_ROOT_PATH_MODE_INCLUDE=ONLY \
        -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
        -DCMAKE_C_FLAGS="${COMMON_CFLAGS} ${COMMON_CPPFLAGS} -fPIC -DHAVE_NANOSLEEP=1 -DHAVE_SLEEP=1" \
        -DCMAKE_EXE_LINKER_FLAGS="${COMMON_LDFLAGS} ${COMMON_LIBS}" \
        -DCMAKE_SHARED_LINKER_FLAGS="${COMMON_LDFLAGS} ${COMMON_LIBS}" \
        -DCMAKE_C_STANDARD_LIBRARIES="${COMMON_LIBS}" \
        -DBUILD_SHARED_LIBS=ON \
        -DBUILD_EXAMPLES=OFF \
        -DBUILD_TESTS=OFF \
        "${source_directory}" \
        > "${LOGS}/freealut-cmake.log" 2>&1 \
    || { log "  freealut cmake FAILED:"; tail -30 "${LOGS}/freealut-cmake.log"; return 1; }

    log "  Building freealut..."
    logged_make "${LOGS}/freealut-make.log" -j"${NPROC}"

    log "  Installing freealut to staging..."
    logged_make "${LOGS}/freealut-install.log" install DESTDIR="${staging_destination}"

    # Stage for downstream (xpilot)
    cp -rP "${staging_destination}${PREFIX}/lib"/libalut.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/freealut.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/freealut"
}
