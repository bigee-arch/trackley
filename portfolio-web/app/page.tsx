'use client'

import { useEffect, useState } from 'react'
import Hero from '@/components/Hero'
import About from '@/components/About'
import Portfolio from '@/components/Portfolio'
import Contact from '@/components/Contact'
import Footer from '@/components/Footer'
import LoadingScreen from '@/components/LoadingScreen'
import ThemeToggle from '@/components/ThemeToggle'
import CustomCursor from '@/components/CustomCursor'
import Navbar from '@/components/Navbar'

export default function Home() {
  const [loading, setLoading] = useState(true)
  const [darkMode, setDarkMode] = useState(false)

  useEffect(() => {
    // Check for saved theme preference
    const savedTheme = localStorage.getItem('theme')
    if (savedTheme === 'dark') {
      setDarkMode(true)
      document.documentElement.classList.add('dark')
    }

    // Simulate loading
    setTimeout(() => {
      setLoading(false)
    }, 2000)
  }, [])

  const toggleTheme = () => {
    const newTheme = !darkMode
    setDarkMode(newTheme)
    if (newTheme) {
      document.documentElement.classList.add('dark')
      localStorage.setItem('theme', 'dark')
    } else {
      document.documentElement.classList.remove('dark')
      localStorage.setItem('theme', 'light')
    }
  }

  if (loading) {
    return <LoadingScreen />
  }

  return (
    <main className="relative min-h-screen">
      <CustomCursor />
      <Navbar />
      <ThemeToggle darkMode={darkMode} toggleTheme={toggleTheme} />
      <div id="hero">
        <Hero />
      </div>
      <About />
      <Portfolio />
      <Contact />
      <Footer />
    </main>
  )
}
