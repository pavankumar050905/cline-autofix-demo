function add(a, b) {
  // Intentional bug for demo: concatenation instead of numeric add
  return Number(a) + Number(b);
}
module.exports = { add };
