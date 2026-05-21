<template>
  <div class="min-h-screen bg-gray-50 p-8">
    <div class="max-w-4xl mx-auto">
      <Link href="/categories" class="text-sm text-muted hover:underline">
        Categories →
      </Link>

      <Link href="/transactions" class="text-sm text-muted hover:underline ml-4">
        Transactions →
      </Link>
      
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
            <div class="flex gap-2">
              <UButton size="xs" color="neutral" variant="outline" @click="startEditing(wallet)">
                Edit
              </UButton>
              <UButton size="xs" color="error" variant="outline" @click="startDeleting(wallet)">
                Delete
              </UButton>
            </div>
          </div>
          <p class="mt-2 text-2xl font-bold" :class="wallet.balance >= 0 ? 'text-emerald-600' : 'text-red-600'">
            {{ formatAmount(wallet.balance) }} JOD
          </p>
        </UCard>
      </div>

      <div v-if="wallets.length === 0" class="text-center py-12 text-muted">
        <p class="text-lg">No wallets yet. Create one to get started!</p>
      </div>

      <div class="mt-8 mb-4">
        <h2 class="text-xl font-semibold text-highlighted">Quick Add Transaction</h2>
      </div>

      <UCard>
        <div class="flex gap-2 mb-4">
          <UButton
            :color="transactionForm.transaction.transaction_type === 'expense' ? 'primary' : 'neutral'"
            :variant="transactionForm.transaction.transaction_type === 'expense' ? 'solid' : 'outline'"
            @click="transactionForm.transaction.transaction_type = 'expense'"
          >
            Expense
          </UButton>
          <UButton
            :color="transactionForm.transaction.transaction_type === 'income' ? 'primary' : 'neutral'"
            :variant="transactionForm.transaction.transaction_type === 'income' ? 'solid' : 'outline'"
            @click="transactionForm.transaction.transaction_type = 'income'"
          >
            Income
          </UButton>
        </div>

        <UInput
          v-model="transactionForm.transaction.description"
          placeholder="Description (e.g., Groceries)"
          class="mb-4"
        />
        <UInput
          v-model="transactionForm.transaction.amount"
          type="number"
          placeholder="Amount"
          class="mb-4"
        />
        <UInput
          v-model="transactionForm.transaction.date"
          type="date"
          class="mb-4"
        />

        <p class="text-sm text-muted mb-2">Wallet</p>
        <div class="flex flex-wrap gap-2 mb-4">
          <UButton
            v-for="wallet in wallets"
            :key="wallet.id"
            :color="transactionForm.transaction.wallet_id === wallet.id ? 'primary' : 'neutral'"
            :variant="transactionForm.transaction.wallet_id === wallet.id ? 'solid' : 'outline'"
            @click="transactionForm.transaction.wallet_id = wallet.id"
          >
            {{ wallet.name }}
          </UButton>
        </div>

        <div v-if="transactionForm.transaction.transaction_type === 'expense'">
          <div class="flex flex-wrap gap-2 mb-4">
            <UButton
              v-for="category in categories"
              :key="category.id"
              :color="transactionForm.transaction.category_id === category.id ? 'primary' : 'neutral'"
              :variant="transactionForm.transaction.category_id === category.id ? 'solid' : 'outline'"
              @click="transactionForm.transaction.category_id = category.id"
            >
              {{ category.name }}
            </UButton>
          </div>

          <UInput
            v-model="transactionForm.transaction.spent_by"
            placeholder="Spent by (e.g., Sara)"
            class="mb-4"
          />
        </div>

        <UButton
          color="primary"
          :loading="transactionForm.processing"
          @click="submitTransaction"
        >
          Add transaction
        </UButton>
      </UCard>

      <UModal v-model:open="showCreateModal">
        <template #content>
          <div class="p-6">
            <h3 class="text-lg font-semibold text-highlighted mb-4">Create New Wallet</h3>
            <form @submit.prevent="submitWallet">
              <UInput
                v-model="walletForm.wallet.name"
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

      <UModal v-model:open="showEditModal">
        <template #content>
          <div class="p-6">
            <h3 class="text-lg font-semibold text-highlighted mb-4">Rename Wallet</h3>
            <form @submit.prevent="submitEdit">
              <UInput
                v-model="editForm.wallet.name"
                placeholder="New wallet name"
                class="mb-4"
              />
              <div class="flex justify-end gap-2">
                <UButton color="neutral" variant="outline" @click="editingWallet = null">
                  Cancel
                </UButton>
                <UButton type="submit" color="primary" :loading="editForm.processing">
                  Save
                </UButton>
              </div>
            </form>
          </div>
        </template>
      </UModal>

      <UModal v-model:open="showDeleteModal">
        <template #content>
          <div class="p-6">
            <h3 class="text-lg font-semibold text-highlighted mb-4">Delete Wallet</h3>
            <p class="text-muted mb-4">
              Are you sure you want to delete <strong>{{ deletingWallet?.name }}</strong>?
              All transactions in this wallet will be permanently deleted.
            </p>
            <div class="flex justify-end gap-2">
              <UButton color="neutral" variant="outline" @click="deletingWallet = null">
                Cancel
              </UButton>
              <UButton color="error" @click="submitDelete">
                Delete
              </UButton>
            </div>
          </div>
        </template>
      </UModal>
    </div>
  </div>
</template>

<script setup>
import { computed, ref, watch } from 'vue'
import { useForm, Link, usePage, router } from '@inertiajs/vue3'

defineProps({
  wallets: Array,
  categories: Array
})

const page = usePage()

const toast = useToast()

router.on('success', () => {
  const flash = page.props.flash
  if (flash.notice) {
    toast.add({ title: flash.notice, color: 'success' })
  }
  if (flash.alert) {
    toast.add({ title: flash.alert, color: 'error' })
  }
})

const showCreateModal = ref(false)

const editingWallet = ref(null)

const deletingWallet = ref(null)

const editForm = useForm({
  wallet:  {
    name: ''
  }
})

const startEditing = (wallet) => {
  editingWallet.value = wallet
  editForm.wallet.name = wallet.name
}

const showEditModal = computed({
  get: () => editingWallet.value !== null,
  set: (value) => {
    if (!value) editingWallet.value = null
  }
})

const submitEdit = () => {
  editForm.patch(`/wallets/${editingWallet.value.id}`, {
    onSuccess: () => {
      editingWallet.value = null
      editForm.reset()
    }
  })
}

const startDeleting = (wallet) => {
  deletingWallet.value = wallet
}

const submitDelete = () => {
  router.delete(`/wallets/${deletingWallet.value.id}`, {
    onSuccess: () => {
      deletingWallet.value = null
    }
  })
}

const showDeleteModal = computed({
  get: () => deletingWallet.value !== null,
  set: (value) => {
    if (!value) deletingWallet.value = null
  }
})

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

const transactionForm = useForm({
  transaction: {
    description: '',
    amount: '',
    date: new Date().toISOString().split('T')[0],
    transaction_type: 'expense',
    wallet_id: '',
    category_id: '',
    spent_by: ''
  }
})

const submitTransaction = () => {
  transactionForm.post('/transactions', {
    onSuccess: () => {
      transactionForm.reset()
    }
  })
}
</script>
