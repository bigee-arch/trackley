'use client'

import { useState, useEffect, useRef } from 'react'
import { motion, useInView } from 'framer-motion'
import { collection, query, orderBy, onSnapshot } from 'firebase/firestore'
import { db, firebaseReady } from '@/firebase-config'
import PortfolioItem from './PortfolioItem'
import PortfolioModal from './PortfolioModal'
import { FiFilter } from 'react-icons/fi'

interface PortfolioItem {
  id: string
  title: string
  description: string
  image: string
  category: 'Photography' | 'Graphic Design'
  createdAt: any
}

export default function Portfolio() {
  const [items, setItems] = useState<PortfolioItem[]>([])
  const [filteredItems, setFilteredItems] = useState<PortfolioItem[]>([])
  const [selectedCategory, setSelectedCategory] = useState<string>('All')
  const [selectedItem, setSelectedItem] = useState<PortfolioItem | null>(null)
  const [searchQuery, setSearchQuery] = useState('')
  const ref = useRef(null)
  const isInView = useInView(ref, { once: true, margin: '-100px' })

  useEffect(() => {
    if (!firebaseReady || !db) {
      const demo: PortfolioItem[] = [
        {
          id: 'demo-1',
          title: 'Brand Identity Concept',
          description: 'Minimal logo + typography system for a modern brand.',
          image: '',
          category: 'Graphic Design',
          createdAt: null,
        },
        {
          id: 'demo-2',
          title: 'Street Portrait Series',
          description: 'A candid portrait series with natural light and strong emotion.',
          image: '',
          category: 'Photography',
          createdAt: null,
        },
        {
          id: 'demo-3',
          title: 'Poster Design',
          description: 'A bold poster layout exploring contrast, grid, and color.',
          image: '',
          category: 'Graphic Design',
          createdAt: null,
        },
      ]
      setItems(demo)
      setFilteredItems(demo)
      return
    }

    const q = query(collection(db, 'portfolio'), orderBy('createdAt', 'desc'))
    const unsubscribe = onSnapshot(q, (snapshot) => {
      const portfolioItems: PortfolioItem[] = []
      snapshot.forEach((doc) => {
        portfolioItems.push({ id: doc.id, ...doc.data() } as PortfolioItem)
      })
      setItems(portfolioItems)
      setFilteredItems(portfolioItems)
    })

    return () => unsubscribe()
  }, [])

  useEffect(() => {
    let filtered = items

    if (selectedCategory !== 'All') {
      filtered = filtered.filter((item) => item.category === selectedCategory)
    }

    if (searchQuery) {
      filtered = filtered.filter(
        (item) =>
          item.title.toLowerCase().includes(searchQuery.toLowerCase()) ||
          item.description.toLowerCase().includes(searchQuery.toLowerCase())
      )
    }

    setFilteredItems(filtered)
  }, [selectedCategory, searchQuery, items])

  const categories = ['All', 'Photography', 'Graphic Design']

  return (
    <section
      ref={ref}
      id="portfolio"
      className="py-20 px-4 bg-slate-50 dark:bg-slate-800 relative"
    >
      <div className="max-w-7xl mx-auto">
        <motion.h2
          initial={{ opacity: 0, y: 30 }}
          animate={isInView ? { opacity: 1, y: 0 } : { opacity: 0, y: 30 }}
          transition={{ duration: 0.6 }}
          className="text-4xl md:text-5xl font-bold text-center mb-16 text-slate-900 dark:text-white"
        >
          Portfolio
        </motion.h2>

        {/* Search and Filter */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={isInView ? { opacity: 1, y: 0 } : { opacity: 0, y: 20 }}
          transition={{ duration: 0.6, delay: 0.2 }}
          className="mb-12 flex flex-col md:flex-row gap-4 justify-center items-center"
        >
          <input
            type="text"
            placeholder="Search projects..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="px-6 py-3 rounded-full border-2 border-slate-300 dark:border-slate-600 bg-white dark:bg-slate-700 text-slate-900 dark:text-white focus:outline-none focus:border-indigo-500 w-full md:w-64"
          />
          <div className="flex gap-2 flex-wrap justify-center">
            {categories.map((category) => (
              <button
                key={category}
                onClick={() => setSelectedCategory(category)}
                className={`px-6 py-3 rounded-full font-semibold transition-all duration-300 ${
                  selectedCategory === category
                    ? 'bg-indigo-600 text-white shadow-lg'
                    : 'bg-white dark:bg-slate-700 text-slate-700 dark:text-slate-300 hover:bg-indigo-50 dark:hover:bg-slate-600'
                }`}
              >
                {category}
              </button>
            ))}
          </div>
        </motion.div>

        {/* Portfolio Grid */}
        {filteredItems.length > 0 ? (
          <motion.div
            initial={{ opacity: 0 }}
            animate={isInView ? { opacity: 1 } : { opacity: 0 }}
            transition={{ duration: 0.6, delay: 0.4 }}
            className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6"
          >
            {filteredItems.map((item, index) => (
              <PortfolioItem
                key={item.id}
                item={item}
                index={index}
                onClick={() => setSelectedItem(item)}
              />
            ))}
          </motion.div>
        ) : (
          <motion.div
            initial={{ opacity: 0 }}
            animate={isInView ? { opacity: 1 } : { opacity: 0 }}
            className="text-center py-20"
          >
            <p className="text-xl text-slate-600 dark:text-slate-400">
              {searchQuery || selectedCategory !== 'All'
                ? 'No projects found matching your criteria.'
                : 'No projects available yet. Check back soon!'}
            </p>
          </motion.div>
        )}
      </div>

      {selectedItem && (
        <PortfolioModal item={selectedItem} onClose={() => setSelectedItem(null)} />
      )}
    </section>
  )
}
