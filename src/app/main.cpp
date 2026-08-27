#include "core/Version.hpp"

#include <iostream>

int main() {
  std::cout << "SkyMP MagicLauncher " << magiclauncher::VersionString()
            << "\nDocs: docs/PLAN.md\n"
            << "Status: scaffold — profile activate/launch not implemented yet.\n";
  return 0;
}
