#ifndef CELESTRAK_CONFIG_H
#define CELESTRAK_CONFIG_H

namespace celestrak {
inline constexpr char host[] = "celestrak.org";
inline constexpr char tlePath[] =
    "/NORAD/elements/gp.php?GROUP=visual&FORMAT=tle";
inline constexpr char starlinkTlePath[] =
    "/NORAD/elements/gp.php?GROUP=starlink&FORMAT=tle";
}

#endif
