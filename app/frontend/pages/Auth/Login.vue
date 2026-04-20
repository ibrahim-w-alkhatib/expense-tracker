<template>
  <div class="min-h-screen flex items-center justify-center bg-gray-50 px-4">
    <div class="max-w-md w-full bg-white rounded-2xl shadow-lg p-8">
      <div class="mb-6 text-center">
        <h1 class="text-3xl font-bold text-emerald-600">Expense Tracker</h1>
        <p class="mt-2 text-sm text-gray-500">Sign in to your account</p>
      </div>

      <form @submit.prevent="submit" class="space-y-4">
        <div>
          <label class="block text-sm font-medium text-gray-700 mb-1">Email</label>
          <input
            v-model="form.user.email"
            type="email"
            required
            class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-emerald-500"
            placeholder="you@example.com"
          />
        </div>

        <div>
          <label class="block text-sm font-medium text-gray-700 mb-1">Password</label>
          <input
            v-model="form.user.password"
            type="password"
            required
            class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-emerald-500"
            placeholder="••••••••"
          />
        </div>

        <div class="flex items-center">
          <input v-model="form.user.remember_me" type="checkbox" id="remember" class="mr-2 accent-emerald-600" />
          <label for="remember" class="text-sm text-gray-600">Remember me</label>
        </div>

        <p v-if="errorMessage" class="text-sm text-red-600">{{ errorMessage }}</p>

        <button
          type="submit"
          :disabled="form.processing"
          class="w-full bg-emerald-600 text-white font-semibold py-2 rounded-lg hover:bg-emerald-700 disabled:opacity-60 transition"
        >
          {{ form.processing ? "Signing in..." : "Sign in" }}
        </button>
      </form>

      <p class="mt-6 text-center text-sm text-gray-500">
        No account yet?
        <Link href="/users/sign_up" class="text-emerald-600 font-medium hover:underline">
          Sign up
        </Link>
      </p>
    </div>
  </div>
</template>

<script setup>
import { useForm, Link, usePage } from '@inertiajs/vue3'
import { computed } from 'vue'

const form = useForm({
  user: {
    email: "",
    password: "",
    remember_me: false
  }
})

const page = usePage()

const errorMessage = computed(() => {
  return page.props.flash?.alert || null
})

const submit = () => {
  form.post('/users/sign_in')
}
</script>
