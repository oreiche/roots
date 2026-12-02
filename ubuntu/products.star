# load core template function for defining an image product
load("core/core.star", "image_product", "test_static_validation_job", "test_release_job")

def products():
    return [
        image_product(project="ubuntu", subproject="live", arch="amd64"),
        image_product(project="ubuntu", subproject="live", arch="arm64"),
        image_product(project="ubuntu", subproject="live", arch="riscv64", timeout=24*60*60),
        image_product(project="ubuntu", subproject="preinstalled", arch="arm64", subarch="raspi"),
    ]


def test_jobs(channel, build_job):
    jobs = [
        test_static_validation_job(name="static_validation", stage="test", deps=[build_job]),
        # run desktop installer test (via Jenkins builtin)
        job(
            name="test_desktop_installer",
            stage="test",
            type="builtin",
            call="jenkins_test",
            args=dict(
                test_suite="desktop-installer",
                timeout=7200,
                # manually overwrite image url and hash (until we have publicly reachable object storage URLs)
                debug_image_url="https://releases.ubuntu.com/resolute/ubuntu-26.04-desktop-amd64.iso",
                debug_image_hash="487f87faaf547ea30e0aba4d5b53346292571256b25333a978db1692bcee9dd2",
            ),
            deps=[build_job],
        ),
    ]

    if channel == "release":
        jobs += [test_release_job(name="test_release", stage="test", deps=[build_job])]

    return jobs


defs = struct(
    products = products,
    test_jobs = test_jobs,
)