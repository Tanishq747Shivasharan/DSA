#include <iostream>
using namespace std;

int main() {
    int num;

    // Evaluate if reading into an integer succeeds or enters a failed state
    if(cin >> num ) {
        cout << "Valid input" << endl;
    }
    else {
        cout << "Invalid input" << endl;
    }
    return 0;
}