/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ["./src/**/*.{js,jsx,ts,tsx}"],
  theme: {
    extend: {
      colors: {
        brand: {
          DEFAULT: "#e60012",
          50: "#fff1f0",
          100: "#ffe3e1",
          200: "#ffc9c6",
          300: "#ffa29c",
          400: "#ff6b62",
          500: "#f03226",
          600: "#e60012",
          700: "#cc0010",
          800: "#a30310",
          900: "#800812",
        },
      },
    },
  },
  plugins: [],
};
