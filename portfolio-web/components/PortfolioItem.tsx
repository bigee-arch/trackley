'use client'

import { motion } from 'framer-motion'
import Image from 'next/image'
import { FiEye } from 'react-icons/fi'

interface PortfolioItemProps {
  item: {
    id: string
    title: string
    description: string
    image: string
    category: 'Photography' | 'Graphic Design'
  }
  index: number
  onClick: () => void
}

export default function PortfolioItem({ item, index, onClick }: PortfolioItemProps) {
  return (
    <motion.div
      initial={{ opacity: 0, y: 50 }}
      whileInView={{ opacity: 1, y: 0 }}
      viewport={{ once: true }}
      transition={{ duration: 0.5, delay: index * 0.1 }}
      whileHover={{ y: -10 }}
      className="group relative overflow-hidden rounded-2xl bg-white dark:bg-slate-700 shadow-lg hover:shadow-2xl transition-all duration-300 cursor-pointer"
      onClick={onClick}
    >
      <div className="relative aspect-square overflow-hidden">
        {item.image ? (
          <Image
            src={item.image}
            alt={item.title}
            fill
            className="object-cover group-hover:scale-110 transition-transform duration-500"
          />
        ) : (
          <div className="w-full h-full bg-gradient-to-br from-indigo-100 to-purple-100 dark:from-indigo-900 dark:to-purple-900 flex items-center justify-center">
            <span className="text-6xl">🖼️</span>
          </div>
        )}
        <div className="absolute inset-0 bg-gradient-to-t from-black/60 via-black/0 to-black/0 opacity-0 group-hover:opacity-100 transition-opacity duration-300" />
        <div className="absolute inset-0 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity duration-300">
          <div className="bg-white/90 dark:bg-slate-800/90 rounded-full p-4">
            <FiEye className="w-8 h-8 text-indigo-600" />
          </div>
        </div>
        <div className="absolute top-4 right-4 bg-indigo-600 text-white px-3 py-1 rounded-full text-sm font-semibold">
          {item.category}
        </div>
      </div>
      <div className="p-6">
        <h3 className="text-xl font-bold text-slate-900 dark:text-white mb-2">
          {item.title}
        </h3>
        <p className="text-slate-600 dark:text-slate-400 line-clamp-2">
          {item.description}
        </p>
      </div>
    </motion.div>
  )
}
