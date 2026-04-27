<template>
  <div class="min-h-screen bg-gray-50 p-8">
    <div class="max-w-4xl mx-auto">
      <div class="flex justify-between items-center mb-8">
        <div>
          <h1 class="text-3xl font-bold text-highlighted">Expense Tracker 💰</h1>
          <p class="mt-1 text-muted">Welcome, {{ page.props.current_user.email }}</p>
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
      <UAlert
        v-if="page.props.flash.notice"
        color="success"
        :title="page.props.flash.notice"
        class="mb-4"
      />
      <UAlert
        v-if="page.props.flash.alert"
        color="error"
        :title="page.props.flash.alert"
        class="mb-4"
      />

      <div class="flex justify-between items-center mb-4">
        <h2 class="text-xl font-semibold text-highlighted">Your Wallets</h2>
        <UButton color="primary" @click="showCreateModal = true">
          + New Wallet
        </UButton>
      </div>

      <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
        <UCard v-for="wallet in wallets" :key="wallet.id">
          <div class="flex justify-between items-center">
            <h3 class="text-lg font-semibold text-highlighted">{{ wallet.name }}</h3>
          </div>
          <p class="mt-2 text-2xl font-bold" :class="wallet.balance >= 0 ? 'text-emerald-600' : 'text-red-600'">
            {{ formatAmount(wallet.balance) }} JOD
          </p>
        </UCard>
      </div>

      <div v-if="wallets.length === 0" class="text-center py-12 text-muted">
        <p class="text-lg">No wallets yet. Create one to get started!</p>
      </div>

      <UModal v-model:open="showCreateModal">
        <template #content>
          <div class="p-6">
            <h3 class="text-lg font-semibold text-highlighted mb-4">Create New Wallet</h3>
            <form @submit.prevent="submitWallet">
              <UInput
                v-model="walletForm.name"
                placeholder="Wallet name (e.g., Main, Business Fund)"
                class="mb-4"
                />
                <div class="flex justify-end gap-2">
                  <UButton color="neutral" variant="outline" @click="showCreateModal = false">
                    Cancel
                  </UButton>
                  <UButton type="submit" color="primary" :loading="walletForm.processing">
                    Create
                  </UButton>
                </div>
            </form>
          </div>
        </template>
      </UModal>
      
    </div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { useForm, Link, usePage } from '@inertiajs/vue3'

const page = usePage()

  defineProps({
    wallets: Array
  })

const showCreateModal = ref(false)

const walletForm = useForm({
  wallet: {
    name: ''
  }
})

const submitWallet = () => {
  walletForm.post('/wallets', {
    onSuccess: () => {
      showCreateModal.value = false
      walletForm.reset()
    }
  })
}

  const formatAmount = (amount) => {
    return Number(amount).toLocaleString('en-US', {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2
    })
  }
</script>
