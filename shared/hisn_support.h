// What this package of Hisn runs on, written once. The app and hisnctl compile it; db/tools/make_coverage.py and
// tests/compat/reports.py read this file as text, and db/tools/test_db.py compares it with the README files.
#pragma once

// X(first iOS, last iOS, first processor group, last processor group)
// Groups: 0 = A8 to A11 (arm64), 1 = A12 and A13, 2 = A14 and later, and M.
// These are the versions that Dopamine 3 supports according to its README of November 2026.
#define HISN_SUPPORT_LIST(X) \
    X("15.0", "17.3.1", 0, 2) \
    X("17.4", "18.7.1", 0, 1) \
    X("26.0", "26.0.1", 1, 1)

#define HISN_A13_MODEL 12                            // the highest model number with an A12 or A13: iPhone12,x and iPad12,x
#define HISN_BETA_BUILD "[0-9]{2}[A-Z]5[0-9]{3}[a-z]" // the build number of an iOS beta
