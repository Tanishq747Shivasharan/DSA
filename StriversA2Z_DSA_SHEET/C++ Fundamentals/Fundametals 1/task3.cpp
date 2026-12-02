#include <iostream>
#include <iomanip> // Required for setprecision
using namespace std;

int main() {
    double price = 12.876;
    cout << fixed << setprecision(1) << price;
    return 0;
}