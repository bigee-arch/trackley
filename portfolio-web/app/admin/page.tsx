'use client'

import { useState, useEffect } from 'react'
import { useRouter } from 'next/navigation'
import { signInWithEmailAndPassword, signOut, onAuthStateChanged } from 'firebase/auth'
import { auth, firebaseReady } from '@/firebase-config'
import AdminDashboard from '@/components/admin/AdminDashboard'
import LoginForm from '@/components/admin/LoginForm'
import LoadingScreen from '@/components/LoadingScreen'

export default function AdminPage() {
  const [user, setUser] = useState<any>(null)
  const [loading, setLoading] = useState(true)
  const router = useRouter()

  useEffect(() => {
    if (!firebaseReady || !auth) {
      setLoading(false)
      return
    }
    const unsubscribe = onAuthStateChanged(auth, (currentUser) => {
      setUser(currentUser)
      setLoading(false)
    })

    return () => unsubscribe()
  }, [])

  const handleLogin = async (email: string, password: string) => {
    try {
      if (!firebaseReady || !auth) {
        throw new Error('Firebase is not configured yet. Add `.env.local` and restart the dev server.')
      }
      await signInWithEmailAndPassword(auth, email, password)
    } catch (error: any) {
      throw new Error(error.message || 'Failed to login')
    }
  }

  const handleLogout = async () => {
    try {
      if (!auth) return
      await signOut(auth)
      router.push('/')
    } catch (error) {
      console.error('Error signing out:', error)
    }
  }

  if (loading) {
    return <LoadingScreen />
  }

  if (!firebaseReady || !auth) {
    return (
      <div className="min-h-screen bg-slate-50 dark:bg-slate-900 flex items-center justify-center px-4">
        <div className="max-w-xl w-full bg-white dark:bg-slate-800 rounded-2xl shadow-2xl p-8">
          <h1 className="text-3xl font-bold text-slate-900 dark:text-white mb-3">Admin Setup</h1>
          <p className="text-slate-700 dark:text-slate-300">
            Firebase isn’t configured yet. Create a <code className="px-2 py-1 bg-slate-100 dark:bg-slate-700 rounded">.env.local</code>{' '}
            with your Firebase keys (see <code className="px-2 py-1 bg-slate-100 dark:bg-slate-700 rounded">SETUP.md</code>),
            then restart <code className="px-2 py-1 bg-slate-100 dark:bg-slate-700 rounded">npm run dev</code>.
          </p>
        </div>
      </div>
    )
  }

  return (
    <div className="min-h-screen bg-slate-50 dark:bg-slate-900">
      {user ? (
        <AdminDashboard user={user} onLogout={handleLogout} />
      ) : (
        <LoginForm onLogin={handleLogin} />
      )}
    </div>
  )
}
