<template>
  <div class="min-h-screen bg-gray-50 p-8">
    <div class="max-w-4xl mx-auto">
      <div class="flex justify-between items-center mb-8">
        <div>
          <h1 class="text-4xl font-bold text-emerald-600">Expense Tracker 💰</h1>
          <p class="mt-2 text-gray-600">Welcome back, {{ page.props.current_user.email }}</p>
        </div>
        <Link
          href="/users/sign_out"
          method="delete"
          as="button"
          class="px-4 py-2 bg-red-600 text-white rounded-lg hover:bg-red-700 transition"
        >
          Sign out
        </Link>
      </div>

      <p class="mt-4">Phase 2 — Day 4 — Authentication complete 🎉</p>
    </div>
  </div>
</template>

<script setup>
import { Link, usePage } from '@inertiajs/vue3'

const page = usePage()
</script>
