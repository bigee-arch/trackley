'use client'

import { motion } from 'framer-motion'
import { useInView } from 'framer-motion'
import { useRef } from 'react'
import Image from 'next/image'

export default function About() {
  const ref = useRef(null)
  const isInView = useInView(ref, { once: true, margin: '-100px' })

  return (
    <section
      ref={ref}
      id="about"
      className="py-20 px-4 bg-white dark:bg-slate-900 relative"
    >
      <div className="max-w-6xl mx-auto">
        <motion.h2
          initial={{ opacity: 0, y: 30 }}
          animate={isInView ? { opacity: 1, y: 0 } : { opacity: 0, y: 30 }}
          transition={{ duration: 0.6 }}
          className="text-4xl md:text-5xl font-bold text-center mb-16 text-slate-900 dark:text-white"
        >
          About Me
        </motion.h2>

        <div className="grid md:grid-cols-2 gap-12 items-center">
          <motion.div
            initial={{ opacity: 0, x: -50 }}
            animate={isInView ? { opacity: 1, x: 0 } : { opacity: 0, x: -50 }}
            transition={{ duration: 0.6, delay: 0.2 }}
            className="relative"
          >
            <div className="relative w-full aspect-square max-w-md mx-auto">
              <div className="absolute inset-0 bg-gradient-to-br from-indigo-500 to-purple-500 rounded-2xl transform rotate-6 opacity-20" />
              <div className="relative w-full h-full rounded-2xl overflow-hidden shadow-2xl">
                <div className="w-full h-full bg-gradient-to-br from-indigo-100 to-purple-100 dark:from-indigo-900 dark:to-purple-900 flex items-center justify-center">
                  <span className="text-6xl">📸</span>
                </div>
                {/* Placeholder for profile image - replace with actual image */}
              </div>
            </div>
          </motion.div>

          <motion.div
            initial={{ opacity: 0, x: 50 }}
            animate={isInView ? { opacity: 1, x: 0 } : { opacity: 0, x: 50 }}
            transition={{ duration: 0.6, delay: 0.4 }}
            className="space-y-6"
          >
            <p className="text-lg text-slate-700 dark:text-slate-300 leading-relaxed">
              Welcome to my creative world! I'm Bikrant Syangtan, a passionate photographer and
              graphic designer dedicated to capturing moments and creating visual narratives that
              resonate with audiences.
            </p>
            <p className="text-lg text-slate-700 dark:text-slate-300 leading-relaxed">
              With a keen eye for detail and a love for storytelling, I specialize in transforming
              ideas into compelling visual experiences. Whether through the lens of a camera or the
              canvas of design, I strive to bring creativity and professionalism to every project.
            </p>
            <p className="text-lg text-slate-700 dark:text-slate-300 leading-relaxed">
              My work spans across various styles and mediums, always aiming to exceed expectations
              and deliver results that not only meet but inspire.
            </p>
          </motion.div>
        </div>
      </div>
    </section>
  )
}
