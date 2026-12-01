/* Pseudocode.
function isPrime(n, d):

    if n < 2:
        return false          // 0, 1, negatives are not prime

    if d == n:
        return true           // Base 2: tested every d from 2 to n-1, none divided n

    if n % d == 0:
        return false          // Base 1: found a divisor, so not prime

    return isPrime(n, d + 1)  // d didn't divide n, try the next one 
*/

#include <bits/stdc++.h>
using namespace std;

class Solution {
private:
    // Does any divisor from d up to n-1 divide n?
    bool helper(int n, int d) {
        if (d == n) return true;        // tried 2..n-1, no divisor found
        if (n % d == 0) return false;   // found a divisor
        return helper(n, d + 1);        // try the next divisor
    }

public:
    bool checkPrime(int num) {
        if (num < 2) return false;      // 0, 1, negatives are not prime
        return helper(num, 2);          // start at 2, since 1 tells us nothing
    }
};

int main() {
    Solution s;
    int num;
    cin >> num;
    cout << s.checkPrime(num) << endl;    // 1 (true)
    cout << s.checkPrime(15) << endl;   // 0 (false)
    cout << s.checkPrime(41) << endl;   // 1 (true)
    cout << s.checkPrime(1) << endl;    // 0 (false)
    cout << s.checkPrime(2) << endl;    // 1 (true)
    return 0;
}