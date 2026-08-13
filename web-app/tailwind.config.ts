import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./src/pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/components/**/*.{js,ts,jsx,tsx,mdx}",
    "./src/app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  theme: {
    extend: {
      colors: {
        ink: "#121A2C",
        brand: {
          DEFAULT: "#3D3D7B",
          deep: "#1E1E4A",
          mid: "#5C5C9A",
          soft: "#EEEDF7",
        },
        gold: {
          DEFAULT: "#F9A825",
          soft: "#FFF4D6",
        },
      },
      fontFamily: {
        sans: ["var(--font-jakarta)", "system-ui", "sans-serif"],
      },
      boxShadow: {
        lift: "0 24px 60px -24px rgba(30, 30, 74, 0.35)",
        phone: "0 40px 80px -20px rgba(10, 10, 30, 0.55)",
      },
      maxWidth: {
        site: "72rem",
      },
    },
  },
  plugins: [],
};
export default config;
