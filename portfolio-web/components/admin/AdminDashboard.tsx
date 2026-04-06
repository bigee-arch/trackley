'use client'

import { useState, useEffect } from 'react'
import { motion } from 'framer-motion'
import { collection, addDoc, deleteDoc, doc, onSnapshot, updateDoc } from 'firebase/firestore'
import { ref, uploadBytes, getDownloadURL } from 'firebase/storage'
import { db, storage, firebaseReady } from '@/firebase-config'
import { FiLogOut, FiPlus, FiEdit, FiTrash2, FiUpload, FiUser, FiImage } from 'react-icons/fi'
import toast from 'react-hot-toast'

interface PortfolioItem {
  id: string
  title: string
  description: string
  image: string
  category: 'Photography' | 'Graphic Design'
  createdAt: any
}

interface AdminDashboardProps {
  user: any
  onLogout: () => void
}

export default function AdminDashboard({ user, onLogout }: AdminDashboardProps) {
  const firebaseOk = firebaseReady && !!db && !!storage
  const [activeTab, setActiveTab] = useState<'portfolio' | 'profile'>('portfolio')
  const [portfolioItems, setPortfolioItems] = useState<PortfolioItem[]>([])
  const [showModal, setShowModal] = useState(false)
  const [editingItem, setEditingItem] = useState<PortfolioItem | null>(null)
  const [uploading, setUploading] = useState(false)
  const [formData, setFormData] = useState({
    title: '',
    description: '',
    category: 'Photography' as 'Photography' | 'Graphic Design',
    image: null as File | null,
  })
  const [profileData, setProfileData] = useState({
    bio: '',
    profileImage: null as File | null,
  })

  useEffect(() => {
    if (!firebaseOk || !db) return
    const unsubscribe = onSnapshot(collection(db, 'portfolio'), (snapshot) => {
      const items: PortfolioItem[] = []
      snapshot.forEach((doc) => {
        items.push({ id: doc.id, ...doc.data() } as PortfolioItem)
      })
      setPortfolioItems(items.sort((a, b) => b.createdAt?.seconds - a.createdAt?.seconds))
    })

    return () => unsubscribe()
  }, [])

  const handleImageUpload = async (file: File): Promise<string> => {
    if (!firebaseOk || !storage) {
      throw new Error('Firebase Storage is not configured. Add `.env.local` and restart the dev server.')
    }
    const storageRef = ref(storage, `portfolio/${Date.now()}_${file.name}`)
    await uploadBytes(storageRef, file)
    return await getDownloadURL(storageRef)
  }

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    setUploading(true)

    try {
      if (!firebaseOk || !db) {
        toast.error('Firebase is not configured yet. Add `.env.local` and restart the dev server.')
        return
      }
      let imageUrl = editingItem?.image || ''

      if (formData.image) {
        imageUrl = await handleImageUpload(formData.image)
      }

      const itemData = {
        title: formData.title,
        description: formData.description,
        category: formData.category,
        image: imageUrl,
        createdAt: editingItem?.createdAt || new Date(),
      }

      if (editingItem) {
        await updateDoc(doc(db, 'portfolio', editingItem.id), itemData)
        toast.success('Portfolio item updated!')
      } else {
        await addDoc(collection(db, 'portfolio'), itemData)
        toast.success('Portfolio item added!')
      }

      setShowModal(false)
      setEditingItem(null)
      setFormData({
        title: '',
        description: '',
        category: 'Photography',
        image: null,
      })
    } catch (error) {
      toast.error('Failed to save portfolio item')
      console.error('Error:', error)
    } finally {
      setUploading(false)
    }
  }

  const handleDelete = async (id: string) => {
    if (confirm('Are you sure you want to delete this item?')) {
      try {
        if (!firebaseOk || !db) {
          toast.error('Firebase is not configured yet.')
          return
        }
        await deleteDoc(doc(db, 'portfolio', id))
        toast.success('Portfolio item deleted!')
      } catch (error) {
        toast.error('Failed to delete item')
      }
    }
  }

  const handleEdit = (item: PortfolioItem) => {
    setEditingItem(item)
    setFormData({
      title: item.title,
      description: item.description,
      category: item.category,
      image: null,
    })
    setShowModal(true)
  }

  return (
    <div className="min-h-screen bg-slate-50 dark:bg-slate-900">
      {/* Header */}
      <header className="bg-white dark:bg-slate-800 shadow-lg">
        <div className="max-w-7xl mx-auto px-4 py-4 flex justify-between items-center">
          <h1 className="text-2xl font-bold text-slate-900 dark:text-white">Admin Dashboard</h1>
          <button
            onClick={onLogout}
            className="flex items-center gap-2 px-4 py-2 bg-red-600 hover:bg-red-700 text-white rounded-lg transition-colors"
          >
            <FiLogOut />
            Logout
          </button>
        </div>
      </header>

      {/* Tabs */}
      <div className="max-w-7xl mx-auto px-4 py-6">
        <div className="flex gap-4 mb-6">
          <button
            onClick={() => setActiveTab('portfolio')}
            className={`px-6 py-3 rounded-lg font-semibold transition-colors ${
              activeTab === 'portfolio'
                ? 'bg-indigo-600 text-white'
                : 'bg-white dark:bg-slate-800 text-slate-700 dark:text-slate-300'
            }`}
          >
            Portfolio Management
          </button>
          <button
            onClick={() => setActiveTab('profile')}
            className={`px-6 py-3 rounded-lg font-semibold transition-colors ${
              activeTab === 'profile'
                ? 'bg-indigo-600 text-white'
                : 'bg-white dark:bg-slate-800 text-slate-700 dark:text-slate-300'
            }`}
          >
            Profile Settings
          </button>
        </div>

        {/* Portfolio Tab */}
        {activeTab === 'portfolio' && (
          <div className="bg-white dark:bg-slate-800 rounded-2xl shadow-lg p-6">
            <div className="flex justify-between items-center mb-6">
              <h2 className="text-2xl font-bold text-slate-900 dark:text-white">
                Portfolio Items
              </h2>
              <button
                onClick={() => {
                  setEditingItem(null)
                  setFormData({
                    title: '',
                    description: '',
                    category: 'Photography',
                    image: null,
                  })
                  setShowModal(true)
                }}
                className="flex items-center gap-2 px-4 py-2 bg-indigo-600 hover:bg-indigo-700 text-white rounded-lg transition-colors"
              >
                <FiPlus />
                Add New Item
              </button>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
              {portfolioItems.map((item) => (
                <div
                  key={item.id}
                  className="bg-slate-50 dark:bg-slate-700 rounded-lg overflow-hidden shadow-md"
                >
                  <div className="aspect-video bg-gradient-to-br from-indigo-100 to-purple-100 dark:from-indigo-900 dark:to-purple-900 flex items-center justify-center">
                    {item.image ? (
                      <img
                        src={item.image}
                        alt={item.title}
                        className="w-full h-full object-cover"
                      />
                    ) : (
                      <FiImage className="w-12 h-12 text-slate-400" />
                    )}
                  </div>
                  <div className="p-4">
                    <h3 className="font-bold text-slate-900 dark:text-white mb-1">
                      {item.title}
                    </h3>
                    <p className="text-sm text-slate-600 dark:text-slate-400 mb-2">
                      {item.category}
                    </p>
                    <div className="flex gap-2">
                      <button
                        onClick={() => handleEdit(item)}
                        className="flex-1 px-3 py-2 bg-indigo-600 hover:bg-indigo-700 text-white rounded text-sm transition-colors"
                      >
                        <FiEdit className="inline mr-1" />
                        Edit
                      </button>
                      <button
                        onClick={() => handleDelete(item.id)}
                        className="flex-1 px-3 py-2 bg-red-600 hover:bg-red-700 text-white rounded text-sm transition-colors"
                      >
                        <FiTrash2 className="inline mr-1" />
                        Delete
                      </button>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* Profile Tab */}
        {activeTab === 'profile' && (
          <div className="bg-white dark:bg-slate-800 rounded-2xl shadow-lg p-6">
            <h2 className="text-2xl font-bold text-slate-900 dark:text-white mb-6">
              Profile Settings
            </h2>
            <p className="text-slate-600 dark:text-slate-400">
              Profile management features coming soon...
            </p>
          </div>
        )}
      </div>

      {/* Modal */}
      {showModal && (
        <div
          className="fixed inset-0 bg-black/50 backdrop-blur-sm z-50 flex items-center justify-center p-4"
          onClick={() => setShowModal(false)}
        >
          <motion.div
            initial={{ scale: 0.9, opacity: 0 }}
            animate={{ scale: 1, opacity: 1 }}
            onClick={(e) => e.stopPropagation()}
            className="bg-white dark:bg-slate-800 rounded-2xl p-6 max-w-2xl w-full max-h-[90vh] overflow-y-auto"
          >
            <h2 className="text-2xl font-bold text-slate-900 dark:text-white mb-6">
              {editingItem ? 'Edit Portfolio Item' : 'Add New Portfolio Item'}
            </h2>

            <form onSubmit={handleSubmit} className="space-y-6">
              <div>
                <label className="block text-sm font-semibold text-slate-900 dark:text-white mb-2">
                  Title
                </label>
                <input
                  type="text"
                  required
                  value={formData.title}
                  onChange={(e) => setFormData({ ...formData, title: e.target.value })}
                  className="w-full px-4 py-3 rounded-lg border-2 border-slate-300 dark:border-slate-600 bg-white dark:bg-slate-700 text-slate-900 dark:text-white focus:outline-none focus:border-indigo-500"
                />
              </div>

              <div>
                <label className="block text-sm font-semibold text-slate-900 dark:text-white mb-2">
                  Description
                </label>
                <textarea
                  required
                  rows={4}
                  value={formData.description}
                  onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                  className="w-full px-4 py-3 rounded-lg border-2 border-slate-300 dark:border-slate-600 bg-white dark:bg-slate-700 text-slate-900 dark:text-white focus:outline-none focus:border-indigo-500 resize-none"
                />
              </div>

              <div>
                <label className="block text-sm font-semibold text-slate-900 dark:text-white mb-2">
                  Category
                </label>
                <select
                  value={formData.category}
                  onChange={(e) =>
                    setFormData({
                      ...formData,
                      category: e.target.value as 'Photography' | 'Graphic Design',
                    })
                  }
                  className="w-full px-4 py-3 rounded-lg border-2 border-slate-300 dark:border-slate-600 bg-white dark:bg-slate-700 text-slate-900 dark:text-white focus:outline-none focus:border-indigo-500"
                >
                  <option value="Photography">Photography</option>
                  <option value="Graphic Design">Graphic Design</option>
                </select>
              </div>

              <div>
                <label className="block text-sm font-semibold text-slate-900 dark:text-white mb-2">
                  Image {editingItem && '(leave empty to keep current)'}
                </label>
                <input
                  type="file"
                  accept="image/*"
                  onChange={(e) =>
                    setFormData({
                      ...formData,
                      image: e.target.files?.[0] || null,
                    })
                  }
                  className="w-full px-4 py-3 rounded-lg border-2 border-slate-300 dark:border-slate-600 bg-white dark:bg-slate-700 text-slate-900 dark:text-white focus:outline-none focus:border-indigo-500"
                />
              </div>

              <div className="flex gap-4">
                <button
                  type="button"
                  onClick={() => {
                    setShowModal(false)
                    setEditingItem(null)
                  }}
                  className="flex-1 px-6 py-3 bg-slate-300 dark:bg-slate-600 hover:bg-slate-400 dark:hover:bg-slate-500 text-slate-900 dark:text-white rounded-lg font-semibold transition-colors"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={uploading}
                  className="flex-1 px-6 py-3 bg-indigo-600 hover:bg-indigo-700 disabled:bg-slate-400 text-white rounded-lg font-semibold transition-colors"
                >
                  {uploading ? 'Saving...' : editingItem ? 'Update' : 'Add Item'}
                </button>
              </div>
            </form>
          </motion.div>
        </div>
      )}
    </div>
  )
}
