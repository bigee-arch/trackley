'use client'

import { motion, AnimatePresence } from 'framer-motion'
import Image from 'next/image'
import { FiX } from 'react-icons/fi'

interface PortfolioModalProps {
  item: {
    id: string
    title: string
    description: string
    image: string
    category: 'Photography' | 'Graphic Design'
  }
  onClose: () => void
}

export default function PortfolioModal({ item, onClose }: PortfolioModalProps) {
  return (
    <AnimatePresence>
      <motion.div
        initial={{ opacity: 0 }}
        animate={{ opacity: 1 }}
        exit={{ opacity: 0 }}
        onClick={onClose}
        className="fixed inset-0 z-50 bg-black/80 backdrop-blur-sm flex items-center justify-center p-4"
      >
        <motion.div
          initial={{ scale: 0.9, opacity: 0 }}
          animate={{ scale: 1, opacity: 1 }}
          exit={{ scale: 0.9, opacity: 0 }}
          onClick={(e) => e.stopPropagation()}
          className="bg-white dark:bg-slate-800 rounded-2xl max-w-4xl w-full max-h-[90vh] overflow-y-auto"
        >
          <div className="relative">
            <button
              onClick={onClose}
              className="absolute top-4 right-4 z-10 bg-white dark:bg-slate-800 rounded-full p-2 shadow-lg hover:bg-slate-100 dark:hover:bg-slate-700 transition-colors"
            >
              <FiX className="w-6 h-6 text-slate-900 dark:text-white" />
            </button>
            {item.image ? (
              <div className="relative w-full h-96">
                <Image
                  src={item.image}
                  alt={item.title}
                  fill
                  className="object-cover rounded-t-2xl"
                />
              </div>
            ) : (
              <div className="w-full h-96 bg-gradient-to-br from-indigo-100 to-purple-100 dark:from-indigo-900 dark:to-purple-900 flex items-center justify-center rounded-t-2xl">
                <span className="text-9xl">🖼️</span>
              </div>
            )}
          </div>
          <div className="p-8">
            <div className="mb-4">
              <span className="inline-block bg-indigo-600 text-white px-4 py-1 rounded-full text-sm font-semibold mb-4">
                {item.category}
              </span>
            </div>
            <h2 className="text-3xl font-bold text-slate-900 dark:text-white mb-4">
              {item.title}
            </h2>
            <p className="text-lg text-slate-700 dark:text-slate-300 leading-relaxed">
              {item.description}
            </p>
          </div>
        </motion.div>
      </motion.div>
    </AnimatePresence>
  )
}
