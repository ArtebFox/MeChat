module.exports = {
  root: true,
  env: {
    node: true,
    es2021: true,
  },
  extends: [
    "eslint:recommended"
  ],
  parserOptions: {
    ecmaVersion: 12,
  },
  rules: {
    "indent": ["error", 2],           // indentation 2 espaces
    "max-len": ["error", { "code": 120 }], // max 120 caractères par ligne
    "padded-blocks": "off",           // ignore les blocs vides
    "no-console": "off"               // autorise console.log
  },
};
