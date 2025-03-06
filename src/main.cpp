// sha-zero prototype entry point (the hash library).
#include <iostream>
#include <string>
int main(int argc, char** argv) {
    if (argc > 1 && std::string(argv[1]) == "--version") std::cout << "sha-zero 0.1.0-proto\n";
    else std::cout << "sha-zero: prototype ready\n";
    return 0;
}
