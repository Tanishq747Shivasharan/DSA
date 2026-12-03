#include <bits/stdc++.h>
using namespace std;

class Solution {
private:
    bool isSortedHelper(vector<int>& nums, int i) {
        int n = (int)nums.size();

        // Base case: no element to the right of i, so no pair left to break the rule.
        // ">=" also covers the empty array (n = 0, i = 0 >= -1).
        if (i >= n - 1) {
            return true;
        }

        // This pair breaks the rule: stop immediately.
        if (nums[i] > nums[i + 1]) {
            return false;
        }

        // This pair is fine: the answer depends on the rest.
        return isSortedHelper(nums, i + 1);
    }

public:
    bool isSorted(vector<int>& nums) {
        return isSortedHelper(nums, 0);
    }
};

int main() {
    Solution s;

    vector<int> a = {1, 2, 3, 4, 5};   // expected: true
    vector<int> b = {1, 2, 1, 4, 5};   // expected: false
    vector<int> c = {1, 2, 2, 4};      // expected: true  (equal neighbours are allowed)
    vector<int> d = {7};               // expected: true  (single element)
    vector<int> e = {};                // expected: true  (empty array)
    vector<int> f = {5, 4, 3};         // expected: false (fully reversed)

    cout << boolalpha;                 // prints true/false instead of 1/0

    cout << s.isSorted(a) << endl;
    cout << s.isSorted(b) << endl;
    cout << s.isSorted(c) << endl;
    cout << s.isSorted(d) << endl;
    cout << s.isSorted(e) << endl;
    cout << s.isSorted(f) << endl;
}