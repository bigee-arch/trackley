'use client'

import { motion } from 'framer-motion'
import { FiSun, FiMoon } from 'react-icons/fi'

interface ThemeToggleProps {
  darkMode: boolean
  toggleTheme: () => void
}

export default function ThemeToggle({ darkMode, toggleTheme }: ThemeToggleProps) {
  return (
    <motion.button
      initial={{ opacity: 0, scale: 0 }}
      animate={{ opacity: 1, scale: 1 }}
      transition={{ delay: 0.5 }}
      onClick={toggleTheme}
      className="fixed top-6 right-6 z-40 p-3 rounded-full bg-white dark:bg-slate-800 shadow-lg hover:shadow-xl transition-shadow duration-300"
      aria-label="Toggle theme"
    >
      <motion.div
        animate={{ rotate: darkMode ? 180 : 0 }}
        transition={{ duration: 0.3 }}
      >
        {darkMode ? (
          <FiSun className="w-6 h-6 text-yellow-500" />
        ) : (
          <FiMoon className="w-6 h-6 text-slate-700" />
        )}
      </motion.div>
    </motion.button>
  )
}
